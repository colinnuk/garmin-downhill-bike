import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Session summary shown after Save: the day's totals, until START or BACK exits.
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

class SummaryDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        System.exit();
    }

    function onBack() as Boolean {
        System.exit();
    }
}
