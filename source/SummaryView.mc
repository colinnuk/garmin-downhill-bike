import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Session summary shown after Save: the day's totals.
class SummaryView extends WatchUi.View {

    private var _stats as SessionStats;
    private var _screen as SessionScreen;

    function initialize(stats as SessionStats) {
        View.initialize();
        _stats = stats;
        _screen = new SessionScreen(WatchUi.loadResource(Rez.Strings.SummaryTitle) as String);
    }

    function onLayout(dc as Dc) as Void {
        _screen.layout(dc);
    }

    function onUpdate(dc as Dc) as Void {
        _screen.draw(dc, _stats);
    }
}

// START opens Runs / Exit (Runs only once a run has finished); BACK exits.
class SummaryDelegate extends WatchUi.BehaviorDelegate {

    private var _finishedRuns as Array<RunStats>;

    function initialize(finishedRuns as Array<RunStats>) {
        BehaviorDelegate.initialize();
        _finishedRuns = finishedRuns;
    }

    function onSelect() as Boolean {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.SummaryTitle});
        if (_finishedRuns.size() > 0) {
            menu.addItem(new WatchUi.MenuItem(Rez.Strings.Runs, null, :runs, null));
        }
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.Exit, null, :exit, null));
        WatchUi.pushView(menu, new SummaryMenuDelegate(_finishedRuns), WatchUi.SLIDE_UP);
        return true;
    }

    function onBack() as Boolean {
        System.exit();
    }
}
