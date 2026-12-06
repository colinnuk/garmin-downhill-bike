import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Session summary shown after Save: the day's totals, until START or BACK exits.
class SummaryView extends WatchUi.View {

    private var _stats as SessionStats;
    private var _title as String;

    function initialize(stats as SessionStats) {
        View.initialize();
        _stats = stats;
        _title = WatchUi.loadResource(Rez.Strings.SummaryTitle) as String;
    }

    function onUpdate(dc as Dc) as Void {
        StatsGrid.drawSession(dc, _title, _stats);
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
