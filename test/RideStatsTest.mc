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
