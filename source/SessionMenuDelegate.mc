import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Resume / Save / Discard / Settings. BACK on the menu behaves like Resume.
class SessionMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _controller as RecordingController;

    function initialize(controller as RecordingController) {
        Menu2InputDelegate.initialize();
        _controller = controller;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :resume) {
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :save) {
            _controller.save();
            WatchUi.switchToView(
                new SummaryView(_controller.getSessionStats()),
                new SummaryDelegate(_controller.getFinishedRuns()),
                WatchUi.SLIDE_UP);
        } else if (id == :discard) {
            WatchUi.pushView(
                new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.DiscardConfirm) as String),
                new DiscardConfirmationDelegate(_controller),
                WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :settings) {
            // BACK from Settings returns to this menu.
            SettingsMenu.push();
        }
    }
}

class DiscardConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    private var _controller as RecordingController;

    function initialize(controller as RecordingController) {
        ConfirmationDelegate.initialize();
        _controller = controller;
    }

    // "No" returns to the menu.
    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _controller.discard();
            System.exit();
        }
        return true;
    }
}
