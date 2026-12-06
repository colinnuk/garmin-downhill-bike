import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

(:test)
function speedIsKilometresPerHourForMetricWatches(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.speedText(10.0, System.UNIT_METRIC), "36.0");
    Test.assertEqual(DisplayUnits.speedLabel(System.UNIT_METRIC), "km/h");
    return true;
}

(:test)
function speedIsMilesPerHourForStatuteWatches(logger as Logger) as Boolean {
    // 10 m/s = 22.37 mph
    Test.assertEqual(DisplayUnits.speedText(10.0, System.UNIT_STATUTE), "22.4");
    Test.assertEqual(DisplayUnits.speedLabel(System.UNIT_STATUTE), "mph");
    return true;
}

(:test)
function speedIsBlankWithoutAReading(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.speedText(null, System.UNIT_METRIC), "--");
    return true;
}

(:test)
function timerShowsMinutesAndSecondsThenHours(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.durationText(0), "0:00");
    Test.assertEqual(DisplayUnits.durationText(65999), "1:05");
    Test.assertEqual(DisplayUnits.durationText(3723000), "1:02:03");
    return true;
}
