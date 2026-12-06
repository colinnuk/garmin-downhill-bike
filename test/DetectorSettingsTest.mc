import Toybox.Lang;
import Toybox.Test;

(:test)
function settingsConvertToTheDetectorConfig(logger as Logger) as Boolean {
    var config = DetectorSettings.toConfig(2000, 20, 30, 8);
    Test.assertEqual(config.climbRateMetresPerHour, 2000.0);
    Test.assertEqual(config.upliftSpeedKmh, 20.0);
    Test.assertEqual(config.holdTimeS, 30.0);
    Test.assertEqual(config.resumeSpeedKmh, 8.0);
    return true;
}

(:test)
function missingSettingsFallBackToTheDefaults(logger as Logger) as Boolean {
    var config = DetectorSettings.toConfig(null, null, null, null);
    Test.assertEqual(config.climbRateMetresPerHour, 1500.0);
    Test.assertEqual(config.upliftSpeedKmh, 15.0);
    Test.assertEqual(config.holdTimeS, 15.0);
    Test.assertEqual(config.resumeSpeedKmh, 6.0);
    return true;
}

(:test)
function nonNumericSettingsFallBackToTheDefaults(logger as Logger) as Boolean {
    var config = DetectorSettings.toConfig("fast", true, "", [1]);
    Test.assertEqual(config.climbRateMetresPerHour, 1500.0);
    Test.assertEqual(config.upliftSpeedKmh, 15.0);
    Test.assertEqual(config.holdTimeS, 15.0);
    Test.assertEqual(config.resumeSpeedKmh, 6.0);
    return true;
}

(:test)
function floatSettingsAreAccepted(logger as Logger) as Boolean {
    var config = DetectorSettings.toConfig(1750.5f, 12.5d, 20l, 6.5f);
    Test.assertEqual(config.climbRateMetresPerHour, 1750.5);
    Test.assertEqual(config.upliftSpeedKmh, 12.5);
    Test.assertEqual(config.holdTimeS, 20.0);
    Test.assertEqual(config.resumeSpeedKmh, 6.5);
    return true;
}

(:test)
function outOfRangeSettingsAreClamped(logger as Logger) as Boolean {
    var low = DetectorSettings.toConfig(0, -5, 0, 0);
    Test.assertEqual(low.climbRateMetresPerHour, DetectorSettings.CLIMB_RATE_MIN.toFloat());
    Test.assertEqual(low.upliftSpeedKmh, DetectorSettings.UPLIFT_SPEED_MIN.toFloat());
    Test.assertEqual(low.holdTimeS, DetectorSettings.HOLD_TIME_MIN.toFloat());
    Test.assertEqual(low.resumeSpeedKmh, DetectorSettings.RESUME_SPEED_MIN.toFloat());

    var high = DetectorSettings.toConfig(100000, 500, 9999, 500);
    Test.assertEqual(high.climbRateMetresPerHour, DetectorSettings.CLIMB_RATE_MAX.toFloat());
    Test.assertEqual(high.upliftSpeedKmh, DetectorSettings.UPLIFT_SPEED_MAX.toFloat());
    Test.assertEqual(high.holdTimeS, DetectorSettings.HOLD_TIME_MAX.toFloat());
    Test.assertEqual(high.resumeSpeedKmh, DetectorSettings.RESUME_SPEED_MAX.toFloat());
    return true;
}

(:test)
function defaultsSitInsideTheirRanges(logger as Logger) as Boolean {
    var defaults = new DetectorConfig();
    var config = DetectorSettings.toConfig(
        defaults.climbRateMetresPerHour, defaults.upliftSpeedKmh, defaults.holdTimeS, defaults.resumeSpeedKmh);
    Test.assertEqual(config.climbRateMetresPerHour, 1500.0);
    Test.assertEqual(config.upliftSpeedKmh, 15.0);
    Test.assertEqual(config.holdTimeS, 15.0);
    Test.assertEqual(config.resumeSpeedKmh, 6.0);
    return true;
}
