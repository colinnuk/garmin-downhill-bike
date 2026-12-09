import Toybox.Lang;
import Toybox.WatchUi;

class RecordingDelegate extends WatchUi.BehaviorDelegate {

    // Current Run, Session, HR & Sensors, Runs; then Map, last, where the watch has one.
    private const MAP_SCREEN = 4;

    private var _controller as RecordingController;
    private var _screen as Number = 0;
    private var _screenCount as Number;

    function initialize(controller as RecordingController) {
        BehaviorDelegate.initialize();
        _controller = controller;
        _screenCount = MapScreen.isAvailable() ? MAP_SCREEN + 1 : MAP_SCREEN;
    }

    // DOWN and UP cycle the data screens, wrapping round.
    function onNextPage() as Boolean {
        showScreen((_screen + 1) % _screenCount, WatchUi.SLIDE_UP);
        return true;
    }

    function onPreviousPage() as Boolean {
        showScreen((_screen + _screenCount - 1) % _screenCount, WatchUi.SLIDE_DOWN);
        return true;
    }

    private function showScreen(screen as Number, transition as WatchUi.SlideType) as Void {
        _screen = screen;
        var view;
        if (screen == 0) {
            view = new CurrentRunView(_controller);
        } else if (screen == 1) {
            view = new SessionView(_controller);
        } else if (screen == 2) {
            view = new HrSensorsView();
        } else if (screen == 3) {
            view = new RunsView(_controller);
        } else {
            view = MapScreen.create();
        }
        WatchUi.switchToView(view, self, transition);
    }

    // START while recording opens Resume / Save / Discard / Settings.
    function onSelect() as Boolean {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Resume, null, :resume, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Save, null, :save, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Discard, null, :discard, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Settings, null, :settings, null));
        WatchUi.pushView(menu, new SessionMenuDelegate(_controller), WatchUi.SLIDE_UP);
        return true;
    }

    // BACK (the lap key) toggles RUN/UPLIFT; it never leaves the app or adds a lap of its own.
    function onBack() as Boolean {
        _controller.toggle();
        WatchUi.requestUpdate();
        return true;
    }
}
