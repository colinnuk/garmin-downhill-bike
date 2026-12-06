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
    private const LEVEL_TOLERANCE_MPH = 200.0;
    // Below this speed (m/s) the rider is stationary, which never changes state.
    private const STATIONARY_SPEED_MPS = 0.5;
    // HR breaks the tie only when the strongest uplift signal is within this fraction of its threshold.
    private const TIE_BAND = 0.2;
    // HR above this fraction of max HR means the climb is human-powered.
    private const HUMAN_POWERED_HR_FRACTION = 0.7;

    private var _config as DetectorConfig;
    private var _state as Detection.State = Detection.STATE_RUN;
    private var _holdStartMs as Number? = null;

    private var _altTimesMs as Array<Number> = [] as Array<Number>;
    private var _altitudes as Array<Float> = [] as Array<Float>;
    private var _speedTimesMs as Array<Number> = [] as Array<Number>;
    private var _speeds as Array<Float> = [] as Array<Float>;
    private var _hrTimesMs as Array<Number> = [] as Array<Number>;
    private var _hrs as Array<Float> = [] as Array<Float>;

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
    function addSample(timestampMs as Number, altitudeM as Float?, speedMps as Float?, hr as Number?) as Detection.Transition {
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
            }
            if (timestampMs - (_holdStartMs as Number) >= _config.holdTimeS * 1000) {
                _state = Detection.STATE_UPLIFT;
                _holdStartMs = null;
                return Detection.TRANSITION_RUN_ENDED;
            }
            return Detection.TRANSITION_NONE;
        }

        if (isRidingOff(climbRate, speed)) {
            _state = Detection.STATE_RUN;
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
            return Detection.TRANSITION_RUN_ENDED;
        }
        _state = Detection.STATE_RUN;
        return Detection.TRANSITION_RUN_STARTED;
    }

    // Uplift condition: altitude rising AND (climbing fast OR moving fast).
    // Near the thresholds, HR breaks the tie: a hard-working rider is climbing under their own power.
    private function isUpliftCondition(climbRate as Float?, speed as Float?, hr as Float?) as Boolean {
        if (climbRate == null || climbRate <= LEVEL_TOLERANCE_MPH) {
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

    // Off the lift: level and moving at riding speed, or descending (but not standing still).
    private function isRidingOff(climbRate as Float?, speed as Float?) as Boolean {
        if (climbRate == null) {
            return false;
        }
        if (climbRate < -LEVEL_TOLERANCE_MPH) {
            return speed == null || speed >= STATIONARY_SPEED_MPS;
        }
        return climbRate <= LEVEL_TOLERANCE_MPH && speed != null && speed * 3.6 >= _config.resumeSpeedKmh;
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
    }
}
