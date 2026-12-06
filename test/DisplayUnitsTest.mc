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
function distanceIsKilometresForMetricWatches(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.distanceText(1240.0, System.UNIT_METRIC), "1.24");
    Test.assertEqual(DisplayUnits.distanceText(1236.0, System.UNIT_METRIC), "1.24");
    Test.assertEqual(DisplayUnits.distanceText(0.0, System.UNIT_METRIC), "0.00");
    Test.assertEqual(DisplayUnits.distanceLabel(System.UNIT_METRIC), "km");
    return true;
}

(:test)
function distanceIsMilesForStatuteWatches(logger as Logger) as Boolean {
    // 1,240 m = 0.7705 mi
    Test.assertEqual(DisplayUnits.distanceText(1240.0, System.UNIT_STATUTE), "0.77");
    // 1,600 m = 0.9942 mi
    Test.assertEqual(DisplayUnits.distanceText(1600.0, System.UNIT_STATUTE), "0.99");
    Test.assertEqual(DisplayUnits.distanceText(0.0, System.UNIT_STATUTE), "0.00");
    Test.assertEqual(DisplayUnits.distanceLabel(System.UNIT_STATUTE), "mi");
    return true;
}

(:test)
function sensorReadingIsBlankWithoutASensor(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.readingText(null), "--");
    Test.assertEqual(DisplayUnits.readingText(0), "0");
    Test.assertEqual(DisplayUnits.readingText(245), "245");
    return true;
}

(:test)
function clockFollowsThe24HourSetting(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.timeOfDayText(14, 5, true), "14:05");
    Test.assertEqual(DisplayUnits.timeOfDayText(0, 30, true), "0:30");
    Test.assertEqual(DisplayUnits.timeOfDayText(14, 5, false), "2:05");
    Test.assertEqual(DisplayUnits.timeOfDayText(0, 30, false), "12:30");
    Test.assertEqual(DisplayUnits.timeOfDayText(12, 0, false), "12:00");
    return true;
}

(:test)
function timerShowsMinutesAndSecondsThenHours(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.durationText(0), "0:00");
    Test.assertEqual(DisplayUnits.durationText(65999), "1:05");
    Test.assertEqual(DisplayUnits.durationText(3723000), "1:02:03");
    return true;
}

(:test)
function elevationIsMetresForMetricWatches(logger as Logger) as Boolean {
    Test.assertEqual(DisplayUnits.elevationText(412.6, System.UNIT_METRIC), "413");
    Test.assertEqual(DisplayUnits.elevationLabel(System.UNIT_METRIC), "m");
    return true;
}

(:test)
function elevationIsFeetForStatuteWatches(logger as Logger) as Boolean {
    // 412.6 m = 1,353.7 ft
    Test.assertEqual(DisplayUnits.elevationText(412.6, System.UNIT_STATUTE), "1354");
    Test.assertEqual(DisplayUnits.elevationLabel(System.UNIT_STATUTE), "ft");
    return true;
}
