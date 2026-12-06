import Toybox.Lang;
import Toybox.WatchUi;

class GpsWaitDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    // BACK on the GPS-wait screen exits the app: leaving it unhandled pops the
    // root view, which closes the app like the native activities do.
    function onBack() as Boolean {
        return false;
    }
}
