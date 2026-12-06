import Toybox.Lang;
import Toybox.Test;

// Builds synthetic sample traces for UpliftDetector tests:
// "N seconds at climb rate X m/h and speed Y km/h", fed at 1 Hz by default.
(:test)
class DetectorTrace {

    public var detector as UpliftDetector;

    private var _nowMs as Number = 0;
    private var _altitudeM as Float = 1000.0;
    private var _intervalMs as Number = 1000;
    private var _jitterM as Float = 0.0;
    private var _hr as Number? = null;
    // Cumulative distance, built up from each segment's speed like an activity's elapsed distance.
    private var _distanceM as Float = 0.0;
    private var _hasDistance as Boolean = true;
    private var _sampleCount as Number = 0;
    private var _transitions as Array<Detection.Transition> = [] as Array<Detection.Transition>;
    private var _transitionTimesMs as Array<Number> = [] as Array<Number>;

    // Default thresholds with the given max HR, which enables the HR tie-breaker.
    static function configWithMaxHr(maxHr as Number) as DetectorConfig {
        var config = new DetectorConfig();
        config.maxHr = maxHr;
        return config;
    }

    function initialize(config as DetectorConfig) {
        detector = new UpliftDetector(config);
    }

    // Time between samples, so tests can show detection follows timestamps, not sample counts.
    function setIntervalMs(intervalMs as Number) as Void {
        _intervalMs = intervalMs;
    }

    // Alternating +/- altitude noise, like a barometric altimeter's.
    function setJitterM(jitterM as Float) as Void {
        _jitterM = jitterM;
    }

    // Heart rate sent with every following sample; null for no HR reading.
    function setHr(hr as Number?) as Void {
        _hr = hr;
    }

    // Whether following samples carry the cumulative distance; without it they send null,
    // as before the first GPS fix. Distance still builds up either way.
    function setDistanceAvailable(available as Boolean) as Void {
        _hasDistance = available;
    }

    // Holds a steady climb rate (negative = descending) and speed for the given time.
    function segment(seconds as Number, climbRateMetresPerHour as Number, speedKmh as Number) as Void {
        var steps = seconds * 1000 / _intervalMs;
        for (var i = 0; i < steps; i++) {
            _altitudeM += climbRateMetresPerHour.toFloat() * _intervalMs / 3600000.0;
            feed(_altitudeM, speedKmh.toFloat() / 3.6);
        }
    }

    // The finished runs, oldest first.
    function finishedRuns() as Array<RunStats> {
        return detector.getFinishedRuns();
    }

    // Like segment, but some samples arrive without altitude or speed.
    function segmentWithGaps(seconds as Number, climbRateMetresPerHour as Number, speedKmh as Number) as Void {
        var steps = seconds * 1000 / _intervalMs;
        for (var i = 0; i < steps; i++) {
            _altitudeM += climbRateMetresPerHour.toFloat() * _intervalMs / 3600000.0;
            var altitude = (i % 3 == 1) ? null : _altitudeM;
            var speed = (i % 4 == 2) ? null : speedKmh.toFloat() / 3.6;
            feed(altitude, speed);
        }
    }

    // Rides a lift from a flat start; asserts it is still RUN just before the hold time
    // and UPLIFT shortly after, with exactly one RUN -> UPLIFT transition.
    function assertLiftBecomesUplift(climbRateMetresPerHour as Number, speedKmh as Number, holdTimeS as Number) as Void {
        segment(30, 0, 12);
        var climbStartS = nowS();
        segment(holdTimeS - 1, climbRateMetresPerHour, speedKmh);
        Test.assertEqualMessage(state(), Detection.STATE_RUN, "uplift before the hold time");
        segment(10, climbRateMetresPerHour, speedKmh);
        Test.assertEqualMessage(state(), Detection.STATE_UPLIFT, "no uplift after the hold time");
        Test.assertEqual(transitionCount(), 1);
        Test.assertEqual(transitionAt(0), Detection.TRANSITION_RUN_ENDED);
        var delayS = lastTransitionTimeS() - climbStartS;
        Test.assertMessage(delayS >= holdTimeS && delayS <= holdTimeS + 8, "uplift confirmed after " + delayS + " s");
        segment(300, climbRateMetresPerHour, speedKmh);
        Test.assertEqual(transitionCount(), 1);
    }

    // Manual override at the current time, recorded like an automatic transition.
    function toggle() as Detection.Transition {
        var transition = detector.toggle();
        record(transition);
        return transition;
    }

    // Within tolerance either side of the expected value.
    static function assertNear(actual as Float, expected as Float, tolerance as Float, what as String) as Void {
        Test.assertMessage((actual - expected).abs() <= tolerance, what + " was " + actual + ", expected " + expected);
    }

    function state() as Detection.State {
        return detector.getState();
    }

    function transitionCount() as Number {
        return _transitions.size();
    }

    function transitionAt(index as Number) as Detection.Transition {
        return _transitions[index];
    }

    // Seconds since the trace began at which the last transition happened, or -1 if none.
    function lastTransitionTimeS() as Float {
        var n = _transitionTimesMs.size();
        return n == 0 ? -1.0 : _transitionTimesMs[n - 1] / 1000.0;
    }

    function nowS() as Float {
        return _nowMs / 1000.0;
    }

    private function feed(altitudeM as Float?, speedMps as Float?) as Void {
        _nowMs += _intervalMs;
        var altitude = altitudeM;
        if (altitude != null && _jitterM != 0.0) {
            altitude += (_sampleCount % 2 == 0) ? _jitterM : -_jitterM;
        }
        _sampleCount++;
        if (speedMps != null) {
            _distanceM += speedMps * _intervalMs / 1000.0;
        }
        record(detector.addSample(_nowMs, altitude, speedMps, _hr, _hasDistance ? _distanceM : null));
    }

    private function record(transition as Detection.Transition) as Void {
        if (transition != Detection.TRANSITION_NONE) {
            _transitions.add(transition);
            _transitionTimesMs.add(_nowMs);
        }
    }
}
