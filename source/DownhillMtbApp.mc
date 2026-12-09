import Toybox.Activity;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.UserProfile;
import Toybox.WatchUi;

class DownhillMtbApp extends Application.AppBase {

    private var _gpsView as GpsWaitView;
    private var _controller as RecordingController;
    private var _alerts as RunAlerts;
    private var _sampleTimer as Timer.Timer;
    // Sample timestamps: milliseconds since the first tick.
    private var _lastTimerMs as Number? = null;
    private var _elapsedMs as Number = 0;

    function initialize() {
        AppBase.initialize();
        _gpsView = new GpsWaitView();
        _controller = new RecordingController(new GarminActivitySession(), new UpliftDetector(detectorConfig()));
        _alerts = new RunAlerts(new WatchAlertOutput(), RunAlerts.loadSetting());
        _controller.setListener(_alerts);
        _sampleTimer = new Timer.Timer();
    }

    // The rider's thresholds, plus max HR from the user profile for the HR tie-breaker.
    private function detectorConfig() as DetectorConfig {
        var config = DetectorSettings.load();
        config.maxHr = HrZones.maxHr(
            UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_BIKING),
            UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC));
        return config;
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
        applySettings();
    }

    // Applies the current settings at once, mid-recording included. Called for phone
    // edits and by the on-watch Settings menu (Properties.setValue doesn't fire
    // onSettingsChanged).
    function applySettings() as Void {
        _controller.setDetectorConfig(detectorConfig());
        _alerts.setEnabled(RunAlerts.loadSetting());
        WatchUi.requestUpdate();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [_gpsView, new GpsWaitDelegate(_controller)];
    }

    // Activity info stays live while the session timer is stopped.
    function onSampleTick() as Void {
        // System.getTimer() wraps after ~25 days of uptime, so the detector is fed time
        // built up from tick-to-tick differences, which stay correct across the wrap.
        var nowMs = System.getTimer();
        var lastMs = _lastTimerMs;
        if (lastMs != null) {
            _elapsedMs += nowMs - lastMs;
        }
        _lastTimerMs = nowMs;
        var info = Activity.getActivityInfo() as Activity.Info;
        _controller.addSample(_elapsedMs, info.altitude, info.currentSpeed, info.currentHeartRate, info.elapsedDistance);
    }

    function onPosition(info as Position.Info) as Void {
        _gpsView.setQuality(info.accuracy);
    }
}
