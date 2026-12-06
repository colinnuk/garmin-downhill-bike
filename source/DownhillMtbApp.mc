import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.Sensor;
import Toybox.WatchUi;

class DownhillMtbApp extends Application.AppBase {

    private var _gpsView as GpsWaitView;
    private var _controller as RecordingController;

    function initialize() {
        AppBase.initialize();
        _gpsView = new GpsWaitView();
        _controller = new RecordingController(new GarminActivitySession());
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
    }

    function onStop(state as Dictionary?) as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [_gpsView, new GpsWaitDelegate(_controller)];
    }

    function onPosition(info as Position.Info) as Void {
        _gpsView.setQuality(info.accuracy);
    }
}
