import Toybox.Lang;
import Toybox.Test;

// Climb rates are m/h (negative = descending) and speeds km/h throughout.

(:test)
function verticalDropCountsOnlyDescentWithinARun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    // 100 m down, a 50 m push-up, then 50 m down: 150 m of descent.
    trace.segment(120, -3000, 25);
    trace.segment(300, 600, 4);
    trace.segment(60, -3000, 25);

    var run = trace.detector.getRunStats();
    DetectorTrace.assertNear(run.verticalDropM, 150.0, 3.0, "run vertical drop");
    DetectorTrace.assertNear(trace.detector.getSessionStats().totalDescentM, 150.0, 3.0, "total descent");
    return true;
}

(:test)
function runCountIncrementsPerRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    Test.assertEqual(trace.detector.getSessionStats().runCount, 1);
    trace.segment(60, -3000, 25);
    trace.segment(120, 2500, 10);
    Test.assertEqual(trace.detector.getSessionStats().runCount, 1);
    Test.assertEqual(trace.detector.getRunStats().number, 1);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.detector.getSessionStats().runCount, 2);
    Test.assertEqual(trace.detector.getRunStats().number, 2);
    trace.segment(120, 2500, 10);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.detector.getSessionStats().runCount, 3);
    Test.assertEqual(trace.detector.getRunStats().number, 3);
    return true;
}

(:test)
function rideTimeAccruesWhileStoppedMidRunAndExcludesUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(60, -3000, 25);
    trace.segment(120, 0, 0);
    trace.segment(60, -3000, 25);
    DetectorTrace.assertNear(trace.detector.getSessionStats().rideTimeMs.toFloat(), 240000.0, 1000.0, "ride time before the lift");

    trace.segment(300, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    // The hold window before uplift was confirmed is rolled back off the run.
    DetectorTrace.assertNear(trace.detector.getRunStats().durationMs.toFloat(), 240000.0, 4000.0, "finished run's duration");
    DetectorTrace.assertNear(trace.detector.getSessionStats().rideTimeMs.toFloat(), 240000.0, 4000.0, "ride time on the lift");

    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    DetectorTrace.assertNear(trace.detector.getSessionStats().rideTimeMs.toFloat(), 297000.0, 7000.0, "ride time after the second run");
    return true;
}

(:test)
function aFastShuttleDoesNotSetMaxSpeed(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 30);
    trace.segment(120, 900, 60);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);

    var run = trace.detector.getRunStats();
    DetectorTrace.assertNear(run.maxSpeedMps, 30.0 / 3.6, 0.01, "run max speed");
    DetectorTrace.assertNear(run.durationMs.toFloat(), 60000.0, 4000.0, "run duration");
    DetectorTrace.assertNear(trace.detector.getSessionStats().maxSpeedMps, 30.0 / 3.6, 0.01, "session max speed");
    return true;
}

(:test)
function sessionMaxSpeedIsTheFastestRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 45);
    trace.segment(120, 2500, 10);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 30);
    DetectorTrace.assertNear(trace.detector.getRunStats().maxSpeedMps, 30.0 / 3.6, 0.01, "second run's max speed");
    DetectorTrace.assertNear(trace.detector.getSessionStats().maxSpeedMps, 45.0 / 3.6, 0.01, "session max speed");
    return true;
}

(:test)
function runDistanceAccruesWhileRiding(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    Test.assertEqual(trace.detector.getRunStats().distanceM, 0.0);
    // 60 s at 18 km/h (5 m/s) is 300 m, then 30 s stopped adds nothing.
    trace.segment(60, -3000, 18);
    trace.segment(30, 0, 0);
    DetectorTrace.assertNear(trace.detector.getRunStats().distanceM, 300.0, 5.0, "run distance");
    return true;
}

(:test)
function runDistanceIsTrimmedWithTheDurationOnUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    // 300 m at 5 m/s, then a lift at 10 km/h that would add ~40 m during the hold time.
    trace.segment(60, -3000, 18);
    trace.segment(300, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);

    var run = trace.detector.getRunStats();
    DetectorTrace.assertNear(run.durationMs.toFloat(), 60000.0, 4000.0, "run duration");
    DetectorTrace.assertNear(run.distanceM, 300.0, 12.0, "run distance");
    return true;
}

(:test)
function aManualEndKeepsAllTheRunsDistance(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    // 295 m riding (the first sample has no earlier reading), then 20 s climbing at
    // 10 km/h (~56 m), ended by hand before the hold time.
    trace.segment(60, -3000, 18);
    trace.segment(20, 2500, 10);
    trace.toggle();
    DetectorTrace.assertNear(trace.detector.getRunStats().distanceM, 350.6, 3.0, "run distance");
    return true;
}

(:test)
function distanceBeforeTheFirstReadingCountsAsNoMovement(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setDistanceAvailable(false);
    trace.segment(30, -3000, 18);
    Test.assertEqual(trace.detector.getRunStats().distanceM, 0.0);
    trace.setDistanceAvailable(true);
    // 150 m before the first reading is never counted; 60 s from then on is ~300 m.
    trace.segment(60, -3000, 18);
    DetectorTrace.assertNear(trace.detector.getRunStats().distanceM, 300.0, 8.0, "run distance");
    return true;
}

(:test)
function distanceOnUpliftCountsTowardNoRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 18);
    // ~830 m on the lift.
    trace.segment(300, 2500, 10);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 18);
    Test.assertEqual(trace.detector.getRunStats().number, 2);
    DetectorTrace.assertNear(trace.detector.getRunStats().distanceM, 300.0, 12.0, "second run's distance");
    return true;
}

(:test)
function finishedRunsHoldEachEndedRunOnceInOrder(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    Test.assertEqual(trace.finishedRuns().size(), 0);
    trace.segment(60, -3000, 18);
    // The run in progress is never listed.
    Test.assertEqual(trace.finishedRuns().size(), 0);

    // Run 1 ends on a lift, run 2 is ridden off it and ended by hand.
    trace.segment(300, 2500, 10);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.finishedRuns().size(), 1);
    trace.toggle();
    // Run 3 is started and ended by hand.
    trace.toggle();
    trace.segment(30, -3000, 25);
    Test.assertEqual(trace.finishedRuns().size(), 2);
    trace.toggle();

    var runs = trace.finishedRuns();
    Test.assertEqual(runs.size(), 3);
    Test.assertEqual(runs[0].number, 1);
    Test.assertEqual(runs[1].number, 2);
    Test.assertEqual(runs[2].number, 3);
    DetectorTrace.assertNear(runs[0].distanceM, 300.0, 12.0, "run 1 distance");
    DetectorTrace.assertNear(runs[1].durationMs.toFloat(), 60000.0, 1000.0, "run 2 duration");
    DetectorTrace.assertNear(runs[2].durationMs.toFloat(), 30000.0, 1000.0, "run 3 duration");
    Test.assertMessage(runs[2] == trace.detector.getRunStats(), "the last finished run is the run stats on uplift");
    return true;
}

(:test)
function manualTogglesEndAndStartRunsInTheStats(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 25);
    trace.segment(20, 0, 0);
    trace.toggle();
    // A manual end has no hold window, so nothing is rolled back.
    var run = trace.detector.getRunStats();
    Test.assertEqual(run.number, 1);
    DetectorTrace.assertNear(run.durationMs.toFloat(), 79000.0, 1000.0, "run duration");
    Test.assertEqual(trace.detector.getSessionStats().runCount, 1);

    trace.segment(60, 0, 0);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    DetectorTrace.assertNear(trace.detector.getSessionStats().rideTimeMs.toFloat(), 79000.0, 1000.0, "ride time on uplift");

    trace.toggle();
    trace.segment(30, -3000, 25);
    Test.assertEqual(trace.detector.getRunStats().number, 2);
    Test.assertEqual(trace.detector.getSessionStats().runCount, 2);
    DetectorTrace.assertNear(trace.detector.getSessionStats().rideTimeMs.toFloat(), 109000.0, 2000.0, "ride time");
    return true;
}
