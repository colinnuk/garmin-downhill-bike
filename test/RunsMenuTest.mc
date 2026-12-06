import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

(:test)
module RunsMenuFixture {

    function run(number as Number, durationMs as Number, distanceM as Float) as RunStats {
        var run = new RunStats(number);
        run.durationMs = durationMs;
        run.distanceM = distanceM;
        return run;
    }
}

(:test)
function runItemLabelShowsNumberAndDuration(logger as Logger) as Boolean {
    Test.assertEqual(RunsMenu.label(RunsMenuFixture.run(7, 222000, 1240.0)), "#7  3:42");
    Test.assertEqual(RunsMenu.label(RunsMenuFixture.run(12, 3725000, 0.0)), "#12  1:02:05");
    return true;
}

(:test)
function runItemSublabelShowsDistanceInWatchUnits(logger as Logger) as Boolean {
    var run = RunsMenuFixture.run(7, 222000, 1240.0);
    Test.assertEqual(RunsMenu.sublabel(run, System.UNIT_METRIC), "1.24 km");
    Test.assertEqual(RunsMenu.sublabel(run, System.UNIT_STATUTE), "0.77 mi");
    return true;
}
