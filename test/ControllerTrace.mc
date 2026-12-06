import Toybox.Lang;

// Feeds a RecordingController synthetic 1 Hz samples:
// "N seconds at climb rate X m/h and speed Y km/h".
(:test)
class ControllerTrace {

    private var _controller as RecordingController;
    private var _nowMs as Number = 0;
    private var _altitudeM as Float = 1000.0;
    private var _distanceM as Float = 0.0;

    // A controller with the default detection thresholds.
    static function newController(session as FakeActivitySession) as RecordingController {
        return new RecordingController(session, new UpliftDetector(new DetectorConfig()));
    }

    function initialize(controller as RecordingController) {
        _controller = controller;
    }

    // Holds a steady climb rate (negative = descending) and speed for the given time.
    function segment(seconds as Number, climbRateMetresPerHour as Number, speedKmh as Number) as Void {
        for (var i = 0; i < seconds; i++) {
            _nowMs += 1000;
            _altitudeM += climbRateMetresPerHour.toFloat() / 3600.0;
            _distanceM += speedKmh.toFloat() / 3.6;
            _controller.addSample(_nowMs, _altitudeM, speedKmh.toFloat() / 3.6, null, _distanceM);
        }
    }

    // A descent, then a chairlift long enough to be confirmed as uplift.
    function rideThenLift() as Void {
        segment(60, -1500, 25);
        segment(60, 1800, 9);
    }

    // Getting off at the top of the lift, then riding off.
    function rideOff() as Void {
        segment(20, 0, 0);
        segment(30, -1500, 25);
    }
}
