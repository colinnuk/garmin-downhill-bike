import Toybox.Lang;

module Detection {

    enum State {
        STATE_RUN,
        STATE_UPLIFT
    }

    enum Transition {
        TRANSITION_NONE,
        TRANSITION_RUN_ENDED,
        TRANSITION_RUN_STARTED
    }
}

// Detection thresholds. Units match the settings the rider sees.
class DetectorConfig {
    public var climbRateMetresPerHour as Float = 1500.0;
    public var upliftSpeedKmh as Float = 15.0;
    public var holdTimeS as Float = 15.0;
    public var resumeSpeedKmh as Float = 6.0;
    // From the user profile; null disables the HR tie-breaker.
    public var maxHr as Number? = null;

    function initialize() {
    }
}

// Decides whether the rider is on a run or on uplift (lift, gondola, shuttle) from
// timestamped altitude and speed samples. Pure logic: no device APIs.
class UpliftDetector {

    // Climb rate and speed are smoothed over this rolling window.
    private const WINDOW_MS = 8000;
    // A climb rate needs at least this much altitude history to be trusted.
    private const MIN_SPAN_MS = 4000;
    // Climb rates within this band (m/h) count as level: neither rising nor descending.
    private const LEVEL_TOLERANCE_METRES_PER_HOUR = 200.0;
    // Below this speed (m/s) the rider is stationary, which never changes state.
    private const STATIONARY_SPEED_MPS = 0.5;
    // HR breaks the tie only when the strongest uplift signal is within this fraction of its threshold.
    private const TIE_BAND = 0.2;
    // HR above this fraction of max HR means the climb is human-powered.
    private const HUMAN_POWERED_HR_FRACTION = 0.7;
    // Altitude has to rise this far above its low point before it is treated as a new
    // high point, so altimeter noise doesn't count as vertical drop.
    private const DROP_DEADBAND_M = 1.0;

    private var _config as DetectorConfig;
    private var _state as Detection.State = Detection.STATE_RUN;
    private var _holdStartMs as Number? = null;
    // On uplift: whether the rider has slowed off the lift (out of the van, off the chair)
    // since it last climbed. Riding off only counts after that.
    private var _hasSlowed as Boolean = false;

    private var _altTimesMs as Array<Number> = [] as Array<Number>;
    private var _altitudes as Array<Float> = [] as Array<Float>;
    private var _speedTimesMs as Array<Number> = [] as Array<Number>;
    private var _speeds as Array<Float> = [] as Array<Float>;
    private var _hrTimesMs as Array<Number> = [] as Array<Number>;
    private var _hrs as Array<Float> = [] as Array<Float>;

    private var _run as RunStats = new RunStats(1);
    // Totals of the finished runs; the run in progress is added on read.
    private var _finished as SessionStats = new SessionStats();
    // Descent is measured down from here.
    private var _dropRefM as Float? = null;
    // When the run's altitude last made a new low: where a climb began.
    private var _lowPointMs as Number? = null;
    private var _lastSampleMs as Number? = null;
    // The last cumulative distance reading, in any state.
    private var _lastDistanceM as Float? = null;
    // Every finished run, oldest first.
    private var _finishedRuns as Array<RunStats> = [] as Array<RunStats>;

    // Run duration, max speed and distance as they stood before each recent sample, for the rollback.
    private var _snapTimesMs as Array<Number> = [] as Array<Number>;
    private var _snapDurationsMs as Array<Number> = [] as Array<Number>;
    private var _snapMaxSpeeds as Array<Float> = [] as Array<Float>;
    private var _snapDistances as Array<Float> = [] as Array<Float>;
    // What the run reverts to if the uplift condition holding now is confirmed.
    private var _rollbackDurationMs as Number = 0;
    private var _rollbackMaxSpeedMps as Float = 0.0;
    private var _rollbackDistanceM as Float = 0.0;

    function initialize(config as DetectorConfig) {
        _config = config;
    }

    // Replaces the thresholds without resetting state; the next sample uses them.
    function setConfig(config as DetectorConfig) as Void {
        _config = config;
    }

    function getState() as Detection.State {
        return _state;
    }

    // Any argument but the timestamp may be null when that reading is unavailable.
    // distanceM is the activity's cumulative elapsed distance.
    function addSample(timestampMs as Number, altitudeM as Float?, speedMps as Float?, hr as Number?,
            distanceM as Float?) as Detection.Transition {
        if (_state == Detection.STATE_RUN) {
            accrueRun(timestampMs, altitudeM, speedMps, distanceM);
        }
        _lastSampleMs = timestampMs;
        if (distanceM != null) {
            _lastDistanceM = distanceM;
        }
        if (altitudeM != null) {
            _altTimesMs.add(timestampMs);
            _altitudes.add(altitudeM);
        }
        if (speedMps != null) {
            _speedTimesMs.add(timestampMs);
            _speeds.add(speedMps);
        }
        if (hr != null) {
            _hrTimesMs.add(timestampMs);
            _hrs.add(hr.toFloat());
        }
        prune(timestampMs);

        var climbRate = climbRateMetresPerHour();
        var speed = average(_speeds);

        if (_state == Detection.STATE_RUN) {
            if (!isUpliftCondition(climbRate, speed, average(_hrs))) {
                _holdStartMs = null;
                return Detection.TRANSITION_NONE;
            }
            if (_holdStartMs == null) {
                _holdStartMs = timestampMs;
                markRollback(timestampMs);
            }
            if (timestampMs - (_holdStartMs as Number) >= _config.holdTimeS * 1000) {
                _state = Detection.STATE_UPLIFT;
                _holdStartMs = null;
                _hasSlowed = false;
                _run.durationMs = _rollbackDurationMs;
                _run.maxSpeedMps = _rollbackMaxSpeedMps;
                _run.distanceM = _rollbackDistanceM;
                endRun();
                return Detection.TRANSITION_RUN_ENDED;
            }
            return Detection.TRANSITION_NONE;
        }

        if (isUpliftCondition(climbRate, speed, average(_hrs))) {
            // Still on the lift, so an earlier slow spell (a van at a junction) doesn't count.
            _hasSlowed = false;
        } else if (isSlowedOff(climbRate, speed)) {
            _hasSlowed = true;
        }
        if (_hasSlowed && isRidingOff(climbRate, speed)) {
            _state = Detection.STATE_RUN;
            startRun();
            return Detection.TRANSITION_RUN_STARTED;
        }
        return Detection.TRANSITION_NONE;
    }

    // Manual override: flips state at once, as an automatic change would, and
    // restarts the hold timer so detection carries on from the new state.
    function toggle() as Detection.Transition {
        _holdStartMs = null;
        if (_state == Detection.STATE_RUN) {
            _state = Detection.STATE_UPLIFT;
            _hasSlowed = false;
            // The rider ended the run themselves, so there's no hold window to roll back.
            endRun();
            return Detection.TRANSITION_RUN_ENDED;
        }
        _state = Detection.STATE_RUN;
        startRun();
        return Detection.TRANSITION_RUN_STARTED;
    }

    // The run in progress while riding; the last finished run while on uplift.
    function getRunStats() as RunStats {
        return _run;
    }

    // Every finished run, oldest first; never the run in progress.
    function getFinishedRuns() as Array<RunStats> {
        return _finishedRuns;
    }

    function getSessionStats() as SessionStats {
        var stats = new SessionStats();
        stats.runCount = _finished.runCount;
        stats.totalDescentM = _finished.totalDescentM;
        stats.maxSpeedMps = _finished.maxSpeedMps;
        stats.rideTimeMs = _finished.rideTimeMs;
        if (_state == Detection.STATE_RUN) {
            addRun(stats, _run);
        }
        return stats;
    }

    private function accrueRun(timestampMs as Number, altitudeM as Float?, speedMps as Float?, distanceM as Float?) as Void {
        _snapTimesMs.add(timestampMs);
        _snapDurationsMs.add(_run.durationMs);
        _snapMaxSpeeds.add(_run.maxSpeedMps);
        _snapDistances.add(_run.distanceM);

        if (_lastSampleMs != null) {
            _run.durationMs += timestampMs - (_lastSampleMs as Number);
        }
        if (distanceM != null && _lastDistanceM != null && distanceM > _lastDistanceM) {
            _run.distanceM += distanceM - (_lastDistanceM as Float);
        }
        if (speedMps != null && speedMps > _run.maxSpeedMps) {
            _run.maxSpeedMps = speedMps;
        }
        if (altitudeM != null) {
            if (_dropRefM == null) {
                _dropRefM = altitudeM;
            } else if (altitudeM < _dropRefM) {
                _run.verticalDropM += _dropRefM - altitudeM;
                _dropRefM = altitudeM;
                _lowPointMs = timestampMs;
            } else if (altitudeM > _dropRefM + DROP_DEADBAND_M) {
                _dropRefM = altitudeM - DROP_DEADBAND_M;
            }
        }
    }

    // The uplift condition lags the start of a climb by a few seconds, so the rollback
    // reaches back to where the climb began (the last low point), but no further than
    // one smoothing window. Only climbing happened since, so vertical drop is kept.
    private function markRollback(holdStartMs as Number) as Void {
        var fromMs = holdStartMs - WINDOW_MS;
        if (_lowPointMs != null && (_lowPointMs as Number) > fromMs) {
            fromMs = _lowPointMs as Number;
        }
        var i = 0;
        while (i < _snapTimesMs.size() - 1 && _snapTimesMs[i] < fromMs) {
            i++;
        }
        _rollbackDurationMs = _snapDurationsMs[i];
        _rollbackMaxSpeedMps = _snapMaxSpeeds[i];
        _rollbackDistanceM = _snapDistances[i];
    }

    // Both the automatic and the manual ending come through here, once per run.
    private function endRun() as Void {
        addRun(_finished, _run);
        _finishedRuns.add(_run);
    }

    private function startRun() as Void {
        _run = new RunStats(_finished.runCount + 1);
        _dropRefM = null;
        _lowPointMs = null;
        _snapTimesMs = [] as Array<Number>;
        _snapDurationsMs = [] as Array<Number>;
        _snapMaxSpeeds = [] as Array<Float>;
        _snapDistances = [] as Array<Float>;
    }

    private function addRun(totals as SessionStats, run as RunStats) as Void {
        totals.runCount += 1;
        totals.totalDescentM += run.verticalDropM;
        totals.rideTimeMs += run.durationMs;
        if (run.maxSpeedMps > totals.maxSpeedMps) {
            totals.maxSpeedMps = run.maxSpeedMps;
        }
    }

    // Uplift condition: altitude rising AND (climbing fast OR moving fast).
    // Near the thresholds, HR breaks the tie: a hard-working rider is climbing under their own power.
    private function isUpliftCondition(climbRate as Float?, speed as Float?, hr as Float?) as Boolean {
        if (climbRate == null || climbRate <= LEVEL_TOLERANCE_METRES_PER_HOUR) {
            return false;
        }
        // The strongest signal, as a fraction of its threshold.
        var strength = climbRate / _config.climbRateMetresPerHour;
        if (speed != null) {
            var speedStrength = speed * 3.6 / _config.upliftSpeedKmh;
            if (speedStrength > strength) {
                strength = speedStrength;
            }
        }
        var maxHr = _config.maxHr;
        if (hr != null && maxHr != null && maxHr > 0
                && strength >= 1.0 - TIE_BAND && strength <= 1.0 + TIE_BAND) {
            return hr <= maxHr * HUMAN_POWERED_HR_FRACTION;
        }
        return strength > 1.0;
    }

    // Getting off the lift: no longer climbing, and below riding speed over the smoothing window.
    private function isSlowedOff(climbRate as Float?, speed as Float?) as Boolean {
        return climbRate != null && climbRate <= LEVEL_TOLERANCE_METRES_PER_HOUR
            && speed != null && speed * 3.6 < _config.resumeSpeedKmh;
    }

    // Off the lift: level and moving at riding speed, or descending (but not standing still).
    // Only checked once the rider has slowed off the lift.
    private function isRidingOff(climbRate as Float?, speed as Float?) as Boolean {
        if (climbRate == null) {
            return false;
        }
        if (climbRate < -LEVEL_TOLERANCE_METRES_PER_HOUR) {
            return speed == null || speed >= STATIONARY_SPEED_MPS;
        }
        return climbRate <= LEVEL_TOLERANCE_METRES_PER_HOUR && speed != null && speed * 3.6 >= _config.resumeSpeedKmh;
    }

    // Least-squares slope of altitude over the window, which also smooths altimeter noise.
    private function climbRateMetresPerHour() as Float? {
        var n = _altTimesMs.size();
        if (n < 2 || _altTimesMs[n - 1] - _altTimesMs[0] < MIN_SPAN_MS) {
            return null;
        }
        var t0 = _altTimesMs[0];
        var sumT = 0.0;
        var sumA = 0.0;
        for (var i = 0; i < n; i++) {
            sumT += (_altTimesMs[i] - t0) / 1000.0;
            sumA += _altitudes[i];
        }
        var meanT = sumT / n;
        var meanA = sumA / n;
        var covariance = 0.0;
        var variance = 0.0;
        for (var i = 0; i < n; i++) {
            var dt = (_altTimesMs[i] - t0) / 1000.0 - meanT;
            covariance += dt * (_altitudes[i] - meanA);
            variance += dt * dt;
        }
        return covariance / variance * 3600.0;
    }

    private function average(values as Array<Float>) as Float? {
        var n = values.size();
        if (n == 0) {
            return null;
        }
        var sum = 0.0;
        for (var i = 0; i < n; i++) {
            sum += values[i];
        }
        return sum / n;
    }

    // Drops samples older than the window, by timestamp rather than count.
    private function prune(nowMs as Number) as Void {
        var oldest = nowMs - WINDOW_MS;
        var drop = 0;
        while (drop < _altTimesMs.size() && _altTimesMs[drop] < oldest) {
            drop++;
        }
        if (drop > 0) {
            _altTimesMs = _altTimesMs.slice(drop, null);
            _altitudes = _altitudes.slice(drop, null);
        }
        drop = 0;
        while (drop < _speedTimesMs.size() && _speedTimesMs[drop] < oldest) {
            drop++;
        }
        if (drop > 0) {
            _speedTimesMs = _speedTimesMs.slice(drop, null);
            _speeds = _speeds.slice(drop, null);
        }
        drop = 0;
        while (drop < _hrTimesMs.size() && _hrTimesMs[drop] < oldest) {
            drop++;
        }
        if (drop > 0) {
            _hrTimesMs = _hrTimesMs.slice(drop, null);
            _hrs = _hrs.slice(drop, null);
        }
        drop = 0;
        while (drop < _snapTimesMs.size() && _snapTimesMs[drop] < oldest) {
            drop++;
        }
        if (drop > 0) {
            _snapTimesMs = _snapTimesMs.slice(drop, null);
            _snapDurationsMs = _snapDurationsMs.slice(drop, null);
            _snapMaxSpeeds = _snapMaxSpeeds.slice(drop, null);
            _snapDistances = _snapDistances.slice(drop, null);
        }
    }
}
