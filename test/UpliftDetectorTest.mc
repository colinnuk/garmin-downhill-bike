import Toybox.Lang;
import Toybox.Test;

// Climb rates are m/h (negative = descending) and speeds km/h throughout.

(:test)
function chairliftBecomesUpliftAfterTheHoldTime(logger as Logger) as Boolean {
    new DetectorTrace(new DetectorConfig()).assertLiftBecomesUplift(2500, 10, 15);
    return true;
}

(:test)
function gondolaBecomesUplift(logger as Logger) as Boolean {
    new DetectorTrace(new DetectorConfig()).assertLiftBecomesUplift(3600, 18, 15);
    return true;
}

(:test)
function shuttleVanBecomesUplift(logger as Logger) as Boolean {
    new DetectorTrace(new DetectorConfig()).assertLiftBecomesUplift(900, 35, 15);
    return true;
}

(:test)
function slowFixedGripChairBecomesUplift(logger as Logger) as Boolean {
    new DetectorTrace(new DetectorConfig()).assertLiftBecomesUplift(2000, 8, 15);
    return true;
}

(:test)
function pushUpStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(60, -2000, 20);
    trace.segment(300, 600, 4);
    trace.segment(300, 400, 3);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function pedalUpStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(300, 1200, 8);
    trace.segment(300, 800, 12);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function pushToALiftThenRidingItEndsTheRunOnce(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(120, -2500, 25);
    trace.segment(120, 800, 4);
    trace.segment(60, 0, 0);
    trace.segment(400, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);
    Test.assertEqual(trace.transitionAt(0), Detection.TRANSITION_RUN_ENDED);
    return true;
}

(:test)
function fastMomentumRiseShorterThanHoldTimeStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(30, -3000, 30);
    trace.segment(10, 3000, 25);
    trace.segment(30, -3000, 30);
    trace.segment(10, 2000, 20);
    trace.segment(30, -3000, 30);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function fastDescentStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(180, -4000, 50);
    trace.segment(60, 0, 40);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function stoppingMidRunStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(60, -3000, 25);
    trace.segment(300, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function flatRunOutStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(60, -3000, 25);
    trace.segment(120, 0, 10);
    trace.segment(60, 0, 3);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function standingAtTheTopStaysUpliftUntilRidingOff(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(300, 2500, 10);
    trace.segment(300, 0, 0);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);
    var rideOffS = trace.nowS();
    trace.segment(30, -2500, 20);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 2);
    Test.assertEqual(trace.transitionAt(1), Detection.TRANSITION_RUN_STARTED);
    Test.assertMessage(trace.lastTransitionTimeS() - rideOffS <= 5, "slow to resume after riding off");
    return true;
}

(:test)
function ridingOffTheTopOfALiftStartsARunWithinSeconds(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    // Rolling off the chair slowly rather than stopping.
    trace.segment(15, 0, 3);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    var rideOffS = trace.nowS();
    trace.segment(30, -3000, 20);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionAt(1), Detection.TRANSITION_RUN_STARTED);
    Test.assertMessage(trace.lastTransitionTimeS() - rideOffS <= 5, "slow to resume after riding off");
    return true;
}

(:test)
function ridingOffOnTheFlatStartsARun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    trace.segment(20, 0, 0);
    var rideOffS = trace.nowS();
    trace.segment(30, 0, 12);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 2);
    Test.assertMessage(trace.lastTransitionTimeS() - rideOffS <= 5, "slow to resume after riding off");
    return true;
}

(:test)
function shuttleOnALevelOrDownhillRoadStaysUpliftUntilItStops(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 30);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    trace.segment(60, 0, 40);
    trace.segment(60, -1500, 40);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);

    trace.segment(20, 0, 0);
    trace.segment(30, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 2);
    return true;
}

(:test)
function slowingBeforeTheLiftClimbsAgainDoesNotCount(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 30);
    // A van waiting at a level junction partway up, then climbing on.
    trace.segment(20, 0, 0);
    trace.segment(120, 2500, 30);
    trace.segment(60, 0, 40);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);
    return true;
}

(:test)
function walkingAtTheTopStaysUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.setJitterM(0.3);
    trace.segment(300, 2500, 10);
    trace.segment(60, 0, 3);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    return true;
}

(:test)
function holdTimeChangeTakesEffectOnTheNextDetection(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    trace.segment(20, 0, 0);
    trace.segment(60, -3000, 25);
    Test.assertEqual(trace.transitionCount(), 2);

    var longerHold = new DetectorConfig();
    longerHold.holdTimeS = 30.0;
    trace.detector.setConfig(longerHold);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);

    var climbStartS = trace.nowS();
    trace.segment(29, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    trace.segment(20, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    var delayS = trace.lastTransitionTimeS() - climbStartS;
    Test.assertMessage(delayS >= 30 && delayS <= 38, "uplift confirmed after " + delayS + " s");
    return true;
}

(:test)
function configChangeDoesNotResetState(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    trace.detector.setConfig(new DetectorConfig());
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    trace.segment(60, 2500, 10);
    Test.assertEqual(trace.transitionCount(), 1);
    return true;
}

(:test)
function detectionFollowsTimestampsNotSampleCounts(logger as Logger) as Boolean {
    var slow = new DetectorTrace(new DetectorConfig());
    slow.setIntervalMs(2000);
    slow.assertLiftBecomesUplift(2500, 10, 15);

    var fast = new DetectorTrace(new DetectorConfig());
    fast.setIntervalMs(250);
    fast.assertLiftBecomesUplift(2500, 10, 15);
    return true;
}

(:test)
function toggleOnARunEndsTheRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 25);

    Test.assertEqual(trace.toggle(), Detection.TRANSITION_RUN_ENDED);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    return true;
}

(:test)
function toggleOnUpliftStartsARun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);

    Test.assertEqual(trace.toggle(), Detection.TRANSITION_RUN_STARTED);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    return true;
}

(:test)
function toggledToRunOnALiftReturnsToUpliftAfterTheHoldTime(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(300, 2500, 10);
    trace.toggle();
    var toggleS = trace.nowS();

    trace.segment(14, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    trace.segment(10, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 3);
    Test.assertEqual(trace.transitionAt(2), Detection.TRANSITION_RUN_ENDED);
    var delayS = trace.lastTransitionTimeS() - toggleS;
    Test.assertMessage(delayS >= 15 && delayS <= 17, "uplift confirmed " + delayS + " s after the toggle");
    return true;
}

(:test)
function toggledToUpliftWhileRidingStaysUpliftUntilTheRiderStops(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(60, -3000, 25);
    trace.toggle();

    trace.segment(30, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);

    trace.segment(20, 0, 0);
    trace.segment(10, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 2);
    Test.assertEqual(trace.transitionAt(1), Detection.TRANSITION_RUN_STARTED);
    return true;
}

(:test)
function toggleRestartsTheHoldTimer(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segment(30, 0, 12);
    trace.segment(10, 2500, 10);
    trace.toggle();
    trace.toggle();

    trace.segment(10, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    trace.segment(10, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    return true;
}

(:test)
function missingAltitudeAndSpeedSamplesAreTolerated(logger as Logger) as Boolean {
    var trace = new DetectorTrace(new DetectorConfig());
    trace.segmentWithGaps(60, -3000, 25);
    trace.segmentWithGaps(120, 800, 4);
    Test.assertEqual(trace.transitionCount(), 0);
    trace.segmentWithGaps(60, 2500, 10);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    trace.segmentWithGaps(20, 0, 0);
    trace.segmentWithGaps(30, -3000, 25);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 2);
    return true;
}

// HR tie-breaker traces use max HR 190, so the 70% line is 133 bpm.
// Default thresholds: 1,500 m/h and 15 km/h, so the +/-20% band is 1,200-1,800 m/h and 12-18 km/h.

(:test)
function nearThresholdClimbWithHighHrStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    trace.setHr(160);
    trace.segment(30, 0, 12);
    trace.segment(300, 1700, 6);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function nearThresholdClimbWithLowHrBecomesUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    trace.setHr(100);
    trace.segment(30, 0, 12);
    trace.segment(300, 1300, 5);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    Test.assertEqual(trace.transitionCount(), 1);
    return true;
}

(:test)
function nearThresholdSpeedWithHighHrStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    trace.setHr(165);
    trace.segment(300, 900, 16);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function hrAtSeventyPercentOfMaxCountsAsUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(200));
    trace.setHr(140);
    trace.segment(300, 1700, 6);
    Test.assertEqual(trace.state(), Detection.STATE_UPLIFT);
    return true;
}

(:test)
function nearThresholdClimbWithoutHrIsDecidedByThresholds(logger as Logger) as Boolean {
    var above = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    above.segment(300, 1700, 6);
    Test.assertEqual(above.state(), Detection.STATE_UPLIFT);

    var below = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    below.segment(300, 1300, 5);
    Test.assertEqual(below.state(), Detection.STATE_RUN);
    return true;
}

(:test)
function hrIsIgnoredWithoutMaxHr(logger as Logger) as Boolean {
    var highHr = new DetectorTrace(new DetectorConfig());
    highHr.setHr(180);
    highHr.segment(300, 1700, 6);
    Test.assertEqual(highHr.state(), Detection.STATE_UPLIFT);

    var lowHr = new DetectorTrace(new DetectorConfig());
    lowHr.setHr(90);
    lowHr.segment(300, 1300, 5);
    Test.assertEqual(lowHr.state(), Detection.STATE_RUN);
    return true;
}

(:test)
function clearLiftWithHighHrStaysUplift(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    trace.setHr(170);
    trace.assertLiftBecomesUplift(2500, 10, 15);
    return true;
}

(:test)
function slowPushWithLowHrStaysRun(logger as Logger) as Boolean {
    var trace = new DetectorTrace(DetectorTrace.configWithMaxHr(190));
    trace.setJitterM(0.3);
    trace.setHr(90);
    trace.segment(60, -2000, 20);
    trace.segment(300, 600, 4);
    Test.assertEqual(trace.state(), Detection.STATE_RUN);
    Test.assertEqual(trace.transitionCount(), 0);
    return true;
}

(:test)
function noAltitudeAtAllNeverChangesState(logger as Logger) as Boolean {
    var detector = new UpliftDetector(new DetectorConfig());
    for (var t = 1; t <= 120; t++) {
        Test.assertEqual(detector.addSample(t * 1000, null, 10.0, null, null), Detection.TRANSITION_NONE);
    }
    Test.assertEqual(detector.getState(), Detection.STATE_RUN);
    return true;
}
