import Toybox.Application;
import Toybox.Lang;
import Toybox.Position;
import Toybox.WatchUi;

class DownhillMtbApp extends Application.AppBase {

    private var _gpsView as GpsWaitView;

    function initialize() {
        AppBase.initialize();
        _gpsView = new GpsWaitView();
    }

    function onStart(state as Dictionary?) as Void {
        Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, method(:onPosition));
    }

    function onStop(state as Dictionary?) as Void {
        Position.enableLocationEvents(Position.LOCATION_DISABLE, method(:onPosition));
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [_gpsView, new GpsWaitDelegate()];
    }

    function onPosition(info as Position.Info) as Void {
        _gpsView.setQuality(info.accuracy);
    }
}
