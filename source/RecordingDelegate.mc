import Toybox.Lang;
import Toybox.WatchUi;

class RecordingDelegate extends WatchUi.BehaviorDelegate {

    private var _controller as RecordingController;
    // The rider's screens, in the order UP/DOWN cycles them, and the one showing.
    private var _screens as Array<ScreenConfig.Screen>;
    private var _index as Number = 0;
    // The list changed in Settings since the current view was built.
    private var _edited as Boolean = false;

    function initialize(controller as RecordingController) {
        BehaviorDelegate.initialize();
        _controller = controller;
        _screens = ScreenStore.load();
    }

    // A fresh view of the current screen, for the first switch to this delegate
    // and for returning to it after the screens are edited.
    function currentView() as WatchUi.View {
        var screen = _screens[_index];
        var type = ScreenConfig.typeOf(screen);
        if (type == ScreenConfig.DATA) {
            return new DataScreenView(_controller, screen);
        } else if (type == ScreenConfig.RUNS) {
            return new RunsView(_controller);
        }
        return MapScreen.create();
    }

    // A new screen list (after an edit), keeping the same position where it can.
    // The view showing is rebuilt on resume().
    function setScreens(screens as Array<ScreenConfig.Screen>) as Void {
        _screens = screens;
        _index = ScreenConfig.clamp(_index, screens.size());
        _edited = true;
    }

    // Closes the START menu (the top view). If the screens were edited meanwhile,
    // the screen under it is swapped for a fresh view at the same (clamped)
    // position, so the stack still holds exactly one screen with this delegate.
    function resume() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        if (_edited) {
            _edited = false;
            WatchUi.switchToView(currentView(), self, WatchUi.SLIDE_IMMEDIATE);
        }
    }

    // DOWN and UP cycle the data screens, wrapping round.
    function onNextPage() as Boolean {
        showScreen(ScreenConfig.next(_index, _screens.size()), WatchUi.SLIDE_UP);
        return true;
    }

    function onPreviousPage() as Boolean {
        showScreen(ScreenConfig.previous(_index, _screens.size()), WatchUi.SLIDE_DOWN);
        return true;
    }

    private function showScreen(index as Number, transition as WatchUi.SlideType) as Void {
        _index = index;
        WatchUi.switchToView(currentView(), self, transition);
    }

    // START while recording opens Resume / Save / Discard / Settings.
    function onSelect() as Boolean {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.AppName});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Resume, null, :resume, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Save, null, :save, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Discard, null, :discard, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Settings, null, :settings, null));
        WatchUi.pushView(menu, new SessionMenuDelegate(_controller, self), WatchUi.SLIDE_UP);
        return true;
    }

    // BACK (the lap key) toggles RUN/UPLIFT; it never leaves the app or adds a lap of its own.
    function onBack() as Boolean {
        _controller.toggle();
        WatchUi.requestUpdate();
        return true;
    }
}
