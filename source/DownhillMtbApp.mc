import Toybox.Activity;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class DownhillMtbApp extends Application.AppBase {

    private var _gpsView as GpsWaitView;
    private var _controller as RecordingController;
    private var _sampleTimer as Timer.Timer;

    function initialize() {
        AppBase.initialize();
        _gpsView = new GpsWaitView();
        _controller = new RecordingController(new GarminActivitySession(), new UpliftDetector(DetectorSettings.load()));
        _sampleTimer = new Timer.Timer();
    }

    function onStart(state as Dictionary?) as Void {
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
        // Paired ANT+/BLE sensors are recorded into the FIT by the session.
        Sensor.setEnabledSensors([
            Sensor.SENSOR_HEARTRATE,
            Sensor.SENSOR_BIKESPEED,
            Sensor.SENSOR_BIKECADENCE,
            Sensor.SENSOR_BIKEPOWER
        ]);
        // The controller ignores samples until recording begins, and keeps taking
        // them while the timer is paused on uplift.
        _sampleTimer.start(method(:onSampleTick), 1000, true);
    }

    function onStop(state as Dictionary?) as Void {
        _sampleTimer.stop();
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    // Settings edited in Garmin Connect / Connect IQ while the app runs.
    function onSettingsChanged() as Void {
        _controller.setDetectorConfig(DetectorSettings.load());
        WatchUi.requestUpdate();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [_gpsView, new GpsWaitDelegate(_controller)];
    }

    // Activity info stays live while the session timer is stopped.
    function onSampleTick() as Void {
        var info = Activity.getActivityInfo() as Activity.Info;
        _controller.addSample(System.getTimer(), info.altitude, info.currentSpeed, info.currentHeartRate);
    }

    function onPosition(info as Position.Info) as Void {
        _gpsView.setQuality(info.accuracy);
    }
}
