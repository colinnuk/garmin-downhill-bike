import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

function metricInputs() as FieldInputs {
    var inputs = new FieldInputs();
    inputs.distanceUnits = System.UNIT_METRIC;
    inputs.elevationUnits = System.UNIT_METRIC;
    return inputs;
}

function statuteInputs() as FieldInputs {
    var inputs = new FieldInputs();
    inputs.distanceUnits = System.UNIT_STATUTE;
    inputs.elevationUnits = System.UNIT_STATUTE;
    return inputs;
}

function assertField(field as DataFields.Field, inputs as FieldInputs, value as String, label as String) as Void {
    var shown = DataFields.format(field, inputs);
    Test.assertEqual(shown[0] as String, value);
    Test.assertEqual(shown[1] as String, label);
}

(:test)
function speedFieldShowsCurrentSpeedOverItsUnit(logger as Logger) as Boolean {
    var inputs = metricInputs();
    inputs.speedMps = 10.0;
    assertField(DataFields.SPEED, inputs, "36.0", "km/h");
    var shown = DataFields.format(DataFields.SPEED, inputs);
    Test.assertEqual(shown[2], Graphics.COLOR_WHITE);
    Test.assertEqual(shown[3], Graphics.COLOR_LT_GRAY);
    inputs = statuteInputs();
    inputs.speedMps = 10.0;
    assertField(DataFields.SPEED, inputs, "22.4", "mph");
    assertField(DataFields.SPEED, metricInputs(), "--", "km/h");
    return true;
}

(:test)
function runFieldsShowTheRunInMetricAndStatute(logger as Logger) as Boolean {
    var metric = metricInputs();
    var statute = statuteInputs();
    var all = [metric, statute] as Array<FieldInputs>;
    for (var i = 0; i < all.size(); i++) {
        all[i].runDurationMs = 65999;
        all[i].runDropM = 412.6;
        all[i].runMaxSpeedMps = 10.0;
        all[i].runDistanceM = 1240.0;
        all[i].runNumber = 3;
    }
    assertField(DataFields.RUN_TIME, metric, "1:05", "run time");
    assertField(DataFields.RUN_DROP, metric, "413", "drop m");
    assertField(DataFields.RUN_DROP, statute, "1354", "drop ft");
    assertField(DataFields.RUN_MAX_SPEED, metric, "36.0", "max km/h");
    assertField(DataFields.RUN_MAX_SPEED, statute, "22.4", "max mph");
    assertField(DataFields.RUN_DISTANCE, metric, "1.24", "run km");
    assertField(DataFields.RUN_DISTANCE, statute, "0.77", "run mi");
    assertField(DataFields.RUN_NUMBER, metric, "3", "run");
    return true;
}

(:test)
function runFieldsStartAtZero(logger as Logger) as Boolean {
    var inputs = metricInputs();
    assertField(DataFields.RUN_TIME, inputs, "0:00", "run time");
    assertField(DataFields.RUN_DROP, inputs, "0", "drop m");
    assertField(DataFields.RUN_MAX_SPEED, inputs, "0.0", "max km/h");
    assertField(DataFields.RUN_DISTANCE, inputs, "0.00", "run km");
    return true;
}

(:test)
function sessionFieldsShowTheTotalsInMetricAndStatute(logger as Logger) as Boolean {
    var metric = metricInputs();
    var statute = statuteInputs();
    var all = [metric, statute] as Array<FieldInputs>;
    for (var i = 0; i < all.size(); i++) {
        all[i].runCount = 7;
        all[i].totalDescentM = 412.6;
        all[i].sessionMaxSpeedMps = 10.0;
        all[i].rideTimeMs = 3723000;
    }
    assertField(DataFields.RUNS, metric, "7", "runs");
    assertField(DataFields.TOTAL_DESCENT, metric, "413", "descent m");
    assertField(DataFields.TOTAL_DESCENT, statute, "1354", "descent ft");
    assertField(DataFields.SESSION_MAX_SPEED, metric, "36.0", "max km/h");
    assertField(DataFields.SESSION_MAX_SPEED, statute, "22.4", "max mph");
    assertField(DataFields.RIDE_TIME, metric, "1:02:03", "ride time");
    return true;
}

(:test)
function heartRateShowsItsZoneInTheLabelColouredByZone(logger as Logger) as Boolean {
    var inputs = metricInputs();
    inputs.heartRate = 140;
    inputs.hrZone = 3;
    var shown = DataFields.format(DataFields.HEART_RATE, inputs);
    Test.assertEqual(shown[0] as String, "140");
    Test.assertEqual(shown[1] as String, "bpm  Z3");
    Test.assertEqual(shown[2], Graphics.COLOR_RED);
    Test.assertEqual(shown[3], Graphics.COLOR_GREEN);
    return true;
}

(:test)
function heartRateWithoutAStrapIsBlankAndGrey(logger as Logger) as Boolean {
    var shown = DataFields.format(DataFields.HEART_RATE, metricInputs());
    Test.assertEqual(shown[0] as String, "--");
    Test.assertEqual(shown[1] as String, "bpm");
    Test.assertEqual(shown[3], Graphics.COLOR_LT_GRAY);
    return true;
}

(:test)
function hrZoneShowsTheZoneInItsColour(logger as Logger) as Boolean {
    var inputs = metricInputs();
    inputs.hrZone = 4;
    assertField(DataFields.HR_ZONE, inputs, "4", "HR zone");
    Test.assertEqual(DataFields.format(DataFields.HR_ZONE, inputs)[2], Graphics.COLOR_ORANGE);
    assertField(DataFields.HR_ZONE, metricInputs(), "--", "HR zone");
    return true;
}

(:test)
function zoneColoursAreGarminsUsualOnes(logger as Logger) as Boolean {
    Test.assertEqual(DataFields.zoneColor(null), Graphics.COLOR_LT_GRAY);
    Test.assertEqual(DataFields.zoneColor(0), Graphics.COLOR_LT_GRAY);
    Test.assertEqual(DataFields.zoneColor(1), Graphics.COLOR_LT_GRAY);
    Test.assertEqual(DataFields.zoneColor(2), Graphics.COLOR_BLUE);
    Test.assertEqual(DataFields.zoneColor(3), Graphics.COLOR_GREEN);
    Test.assertEqual(DataFields.zoneColor(4), Graphics.COLOR_ORANGE);
    Test.assertEqual(DataFields.zoneColor(5), Graphics.COLOR_RED);
    return true;
}

(:test)
function powerAndCadenceAreBlankWithoutASensor(logger as Logger) as Boolean {
    var inputs = metricInputs();
    assertField(DataFields.POWER, inputs, "--", "W");
    assertField(DataFields.CADENCE, inputs, "--", "rpm");
    inputs.power = 245;
    inputs.cadence = 88;
    assertField(DataFields.POWER, inputs, "245", "W");
    assertField(DataFields.CADENCE, inputs, "88", "rpm");
    return true;
}

(:test)
function clockFieldFollowsThe24HourSetting(logger as Logger) as Boolean {
    var inputs = metricInputs();
    inputs.clockHour = 14;
    inputs.clockMinute = 5;
    assertField(DataFields.CLOCK, inputs, "14:05", "time");
    inputs.is24Hour = false;
    assertField(DataFields.CLOCK, inputs, "2:05", "time");
    return true;
}

(:test)
function altitudeAndDistanceFollowTheWatchUnits(logger as Logger) as Boolean {
    var metric = metricInputs();
    var statute = statuteInputs();
    metric.altitudeM = 412.6;
    statute.altitudeM = 412.6;
    metric.distanceM = 1240.0;
    statute.distanceM = 1240.0;
    assertField(DataFields.ALTITUDE, metric, "413", "alt m");
    assertField(DataFields.ALTITUDE, statute, "1354", "alt ft");
    assertField(DataFields.DISTANCE, metric, "1.24", "dist km");
    assertField(DataFields.DISTANCE, statute, "0.77", "dist mi");
    return true;
}

(:test)
function altitudeAndDistanceAreBlankWithoutAReading(logger as Logger) as Boolean {
    assertField(DataFields.ALTITUDE, metricInputs(), "--", "alt m");
    assertField(DataFields.DISTANCE, statuteInputs(), "--", "dist mi");
    return true;
}

(:test)
function catalogueListsSeventeenFieldsByStableId(logger as Logger) as Boolean {
    Test.assertEqual(DataFields.ALL.size(), 17);
    for (var i = 0; i < DataFields.ALL.size(); i++) {
        Test.assertEqual(DataFields.ALL[i] as Number, i);
        Test.assert(DataFields.isField(i));
        Test.assert(DataFields.sample(i as DataFields.Field).length() > 0);
        Test.assert(DataFields.labelSample(i as DataFields.Field).length() > 0);
    }
    // Persisted ids: these must never change.
    Test.assertEqual(DataFields.SPEED as Number, 0);
    Test.assertEqual(DataFields.HEART_RATE as Number, 10);
    Test.assertEqual(DataFields.DISTANCE as Number, 16);
    Test.assert(!DataFields.isField(-1));
    Test.assert(!DataFields.isField(17));
    return true;
}

(:test)
function samplesMatchTodaysScreens(logger as Logger) as Boolean {
    // From CurrentRunView, SessionScreen and HrSensorsView.
    var expected = [
        [DataFields.SPEED, "88.8", "km/h"],
        [DataFields.RUN_TIME, "8:88:88", "run time"],
        [DataFields.RUN_DROP, "8888", "drop ft"],
        [DataFields.RUNS, "888", "runs"],
        [DataFields.TOTAL_DESCENT, "88888", "descent ft"],
        [DataFields.SESSION_MAX_SPEED, "888.8", "max km/h"],
        [DataFields.RIDE_TIME, "88:88:88", "ride time"],
        [DataFields.HEART_RATE, "888", "bpm  Z5"],
        [DataFields.POWER, "8888", "W"],
        [DataFields.CADENCE, "888", "rpm"]
    ] as Array<Array>;
    for (var i = 0; i < expected.size(); i++) {
        var field = expected[i][0] as DataFields.Field;
        Test.assertEqual(DataFields.sample(field), expected[i][1] as String);
        Test.assertEqual(DataFields.labelSample(field), expected[i][2] as String);
    }
    return true;
}
