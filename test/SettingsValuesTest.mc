import Toybox.Lang;
import Toybox.Test;

(:test)
function climbRatePickerRunsFrom300To6000In100s(logger as Logger) as Boolean {
    var s = SettingsValues.CLIMB_RATE;
    Test.assertEqual(SettingsValues.count(s), 58);
    Test.assertEqual(SettingsValues.valueAt(s, 0), 300);
    Test.assertEqual(SettingsValues.valueAt(s, 1), 400);
    Test.assertEqual(SettingsValues.valueAt(s, 57), 6000);
    return true;
}

(:test)
function upliftSpeedPickerRunsFrom5To60In1s(logger as Logger) as Boolean {
    var s = SettingsValues.UPLIFT_SPEED;
    Test.assertEqual(SettingsValues.count(s), 56);
    Test.assertEqual(SettingsValues.valueAt(s, 0), 5);
    Test.assertEqual(SettingsValues.valueAt(s, 1), 6);
    Test.assertEqual(SettingsValues.valueAt(s, 55), 60);
    return true;
}

(:test)
function holdTimePickerRunsFrom5To120In5s(logger as Logger) as Boolean {
    var s = SettingsValues.HOLD_TIME;
    Test.assertEqual(SettingsValues.count(s), 24);
    Test.assertEqual(SettingsValues.valueAt(s, 0), 5);
    Test.assertEqual(SettingsValues.valueAt(s, 1), 10);
    Test.assertEqual(SettingsValues.valueAt(s, 23), 120);
    return true;
}

(:test)
function resumeSpeedPickerRunsFrom2To30In1s(logger as Logger) as Boolean {
    var s = SettingsValues.RESUME_SPEED;
    Test.assertEqual(SettingsValues.count(s), 29);
    Test.assertEqual(SettingsValues.valueAt(s, 0), 2);
    Test.assertEqual(SettingsValues.valueAt(s, 1), 3);
    Test.assertEqual(SettingsValues.valueAt(s, 28), 30);
    return true;
}

(:test)
function pickerOpensOnAnOnStepValue(logger as Logger) as Boolean {
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 1500), 12);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.UPLIFT_SPEED, 15), 10);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, 15), 2);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.RESUME_SPEED, 6), 4);
    return true;
}

(:test)
function offStepValuesSnapToTheNearestStep(logger as Logger) as Boolean {
    // 1520 → 1500, 1580 → 1600, 17 s → 15 s, 18 s → 20 s, 6.4 km/h → 6.
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 1520), 12);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 1580), 13);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, 17), 2);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, 18), 3);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.RESUME_SPEED, 6.4f), 4);
    return true;
}

(:test)
function offStepTiesSnapUp(logger as Logger) as Boolean {
    // 1550 → 1600, 12.5 s → 15 s, 6.5 km/h → 7.
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 1550), 13);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, 12.5d), 2);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.RESUME_SPEED, 6.5f), 5);
    return true;
}

(:test)
function outOfRangeValuesOpenAtTheNearestEnd(logger as Logger) as Boolean {
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 0), 0);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, 100000), 57);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.UPLIFT_SPEED, -5), 0);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.UPLIFT_SPEED, 61l), 55);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, 9999), 23);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.RESUME_SPEED, 1), 0);
    return true;
}

(:test)
function missingValuesOpenOnTheDefault(logger as Logger) as Boolean {
    Test.assertEqual(SettingsValues.valueAt(SettingsValues.CLIMB_RATE,
        SettingsValues.startIndex(SettingsValues.CLIMB_RATE, null)), 1500);
    Test.assertEqual(SettingsValues.valueAt(SettingsValues.UPLIFT_SPEED,
        SettingsValues.startIndex(SettingsValues.UPLIFT_SPEED, "fast")), 15);
    Test.assertEqual(SettingsValues.valueAt(SettingsValues.HOLD_TIME,
        SettingsValues.startIndex(SettingsValues.HOLD_TIME, true)), 15);
    Test.assertEqual(SettingsValues.valueAt(SettingsValues.RESUME_SPEED,
        SettingsValues.startIndex(SettingsValues.RESUME_SPEED, null)), 6);
    return true;
}

(:test)
function sublabelsShowTheValueAndMetricUnit(logger as Logger) as Boolean {
    Test.assertEqual(SettingsValues.valueText(SettingsValues.CLIMB_RATE, 1500), "1500 m/h");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.UPLIFT_SPEED, 15), "15 km/h");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.HOLD_TIME, 15), "15 s");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.RESUME_SPEED, 6), "6 km/h");
    return true;
}

(:test)
function sublabelsShowTheValueTheDetectorUses(logger as Logger) as Boolean {
    // Off-step values are shown as stored, not snapped; out-of-range and missing
    // values as the detector clamps them or falls back.
    Test.assertEqual(SettingsValues.valueText(SettingsValues.CLIMB_RATE, 1550), "1550 m/h");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.RESUME_SPEED, 6.5f), "6.5 km/h");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.CLIMB_RATE, 100000), "6000 m/h");
    Test.assertEqual(SettingsValues.valueText(SettingsValues.HOLD_TIME, null), "15 s");
    return true;
}

(:test)
function defaultsMatchTheDetectorDefaults(logger as Logger) as Boolean {
    var config = DetectorSettings.toConfig(
        SettingsValues.defaultValue(SettingsValues.CLIMB_RATE),
        SettingsValues.defaultValue(SettingsValues.UPLIFT_SPEED),
        SettingsValues.defaultValue(SettingsValues.HOLD_TIME),
        SettingsValues.defaultValue(SettingsValues.RESUME_SPEED));
    Test.assertEqual(config.climbRateMetresPerHour, 1500.0);
    Test.assertEqual(config.upliftSpeedKmh, 15.0);
    Test.assertEqual(config.holdTimeS, 15.0);
    Test.assertEqual(config.resumeSpeedKmh, 6.0);
    return true;
}

(:test)
function pickedValuesRoundTripThroughTheDetectorConfig(logger as Logger) as Boolean {
    var climb = SettingsValues.valueAt(SettingsValues.CLIMB_RATE, 20);
    var speed = SettingsValues.valueAt(SettingsValues.UPLIFT_SPEED, 0);
    var hold = SettingsValues.valueAt(SettingsValues.HOLD_TIME, 23);
    var resume = SettingsValues.valueAt(SettingsValues.RESUME_SPEED, 7);
    var config = DetectorSettings.toConfig(climb, speed, hold, resume);
    Test.assertEqual(config.climbRateMetresPerHour, 2300.0);
    Test.assertEqual(config.upliftSpeedKmh, 5.0);
    Test.assertEqual(config.holdTimeS, 120.0);
    Test.assertEqual(config.resumeSpeedKmh, 9.0);
    // And the picker reopens on the value just picked.
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.CLIMB_RATE, climb), 20);
    Test.assertEqual(SettingsValues.startIndex(SettingsValues.HOLD_TIME, hold), 23);
    return true;
}

(:test)
function settingsWriteTheExistingPropertyKeys(logger as Logger) as Boolean {
    Test.assertEqual(SettingsValues.key(SettingsValues.CLIMB_RATE), "upliftClimbRate");
    Test.assertEqual(SettingsValues.key(SettingsValues.UPLIFT_SPEED), "upliftSpeed");
    Test.assertEqual(SettingsValues.key(SettingsValues.HOLD_TIME), "upliftHoldTime");
    Test.assertEqual(SettingsValues.key(SettingsValues.RESUME_SPEED), "resumeSpeed");
    return true;
}
