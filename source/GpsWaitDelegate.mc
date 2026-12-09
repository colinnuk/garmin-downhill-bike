import Toybox.Lang;
import Toybox.WatchUi;

class GpsWaitDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as RecordingController;

    function initialize(controller as RecordingController) {
        BehaviorDelegate.initialize();
        _controller = controller;
    }

    // START begins recording, like the native activities (which also allow
    // starting before the fix is good).
    function onSelect() as Boolean {
        _controller.begin();
        // Recording opens on the first screen in the rider's list.
        var delegate = new RecordingDelegate(_controller);
        WatchUi.switchToView(delegate.currentView(), delegate, WatchUi.SLIDE_IMMEDIATE);
        return true;
    }

    // MENU (hold UP) opens Settings.
    function onMenu() as Boolean {
        // Not recording yet: screen edits are picked up when recording starts.
        SettingsMenu.push(null);
        return true;
    }

    // BACK on the GPS-wait screen exits the app: leaving it unhandled pops the
    // root view, which closes the app like the native activities do.
    function onBack() as Boolean {
        return false;
    }
}
