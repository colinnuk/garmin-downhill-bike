import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// The post-Save list of every run in the session, newest first. The Runs data
// screen joins label and sublabel into one row, so both read the same.
module RunsMenu {

    // "#7  3:42"
    function label(run as RunStats) as String {
        return Lang.format("#$1$  $2$", [run.number, DisplayUnits.durationText(run.durationMs)]);
    }

    // "1.24 km", in the watch's distance units.
    function sublabel(run as RunStats, units as System.UnitsSystem) as String {
        return DisplayUnits.distanceText(run.distanceM, units) + " " + DisplayUnits.distanceLabel(units);
    }

    // finishedRuns is held oldest first, as the detector keeps it.
    function build(finishedRuns as Array<RunStats>) as WatchUi.Menu2 {
        var units = System.getDeviceSettings().distanceUnits;
        var menu = new WatchUi.Menu2({:title => Rez.Strings.Runs});
        var runs = RunList.latest(finishedRuns, null);
        for (var i = 0; i < runs.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(label(runs[i]), sublabel(runs[i], units), runs[i].number, null));
        }
        return menu;
    }
}

// Runs / Exit, opened by START on the summary. BACK returns to the summary.
class SummaryMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _finishedRuns as Array<RunStats>;

    function initialize(finishedRuns as Array<RunStats>) {
        Menu2InputDelegate.initialize();
        _finishedRuns = finishedRuns;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :runs) {
            WatchUi.pushView(RunsMenu.build(_finishedRuns), new RunsMenuDelegate(), WatchUi.SLIDE_LEFT);
        } else if (id == :exit) {
            System.exit();
        }
    }
}

// Selecting a run does nothing; BACK returns to Runs / Exit.
class RunsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
    }
}
