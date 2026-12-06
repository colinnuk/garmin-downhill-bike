import Toybox.Lang;
import Toybox.WatchUi;

class RecordingDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as RecordingController;

    function initialize(controller as RecordingController) {
        BehaviorDelegate.initialize();
        _controller = controller;
    }

    // START while recording opens Resume / Save / Discard.
    function onSelect() as Boolean {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Resume, null, :resume, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Save, null, :save, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Discard, null, :discard, null));
        WatchUi.pushView(menu, new SessionMenuDelegate(_controller), WatchUi.SLIDE_UP);
        return true;
    }

    // BACK must not leave the app mid-recording.
    function onBack() as Boolean {
        return true;
    }
}
