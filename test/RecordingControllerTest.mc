import Toybox.Lang;
import Toybox.Test;

(:test)
function beginStartsTheSession(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);

    controller.begin();

    Test.assertEqual(session.callLog(), "[start]");
    Test.assertEqual(controller.isRecording(), true);
    return true;
}

(:test)
function saveStopsTheTimerThenSaves(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();

    controller.save();

    Test.assertEqual(session.callLog(), "[start, stop, save]");
    Test.assertEqual(controller.isRecording(), false);
    return true;
}

(:test)
function discardStopsTheTimerThenDiscards(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();

    controller.discard();

    Test.assertEqual(session.callLog(), "[start, stop, discard]");
    Test.assertEqual(controller.isRecording(), false);
    return true;
}

(:test)
function upliftPausesTheTimer(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();

    new ControllerTrace(controller).rideThenLift();

    Test.assertEqual(session.callLog(), "[start, stop]");
    Test.assertEqual(controller.getState(), Detection.STATE_UPLIFT);
    Test.assertEqual(controller.isRecording(), false);
    return true;
}

(:test)
function ridingOffTheLiftResumesTheTimerWithANewLap(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    trace.rideOff();

    Test.assertEqual(session.callLog(), "[start, stop, start, addLap]");
    Test.assertEqual(controller.getState(), Detection.STATE_RUN);
    Test.assertEqual(controller.isRecording(), true);
    return true;
}

(:test)
function laterRunsEachAddOneLap(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    trace.rideOff();
    trace.rideThenLift();
    trace.rideOff();

    Test.assertEqual(session.callLog(), "[start, stop, start, addLap, stop, start, addLap]");
    return true;
}

(:test)
function savingOnUpliftSavesTheStoppedSession(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    new ControllerTrace(controller).rideThenLift();

    controller.save();

    Test.assertEqual(session.callLog(), "[start, stop, save]");
    return true;
}

(:test)
function discardingOnUpliftDiscardsTheStoppedSession(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    new ControllerTrace(controller).rideThenLift();

    controller.discard();

    Test.assertEqual(session.callLog(), "[start, stop, discard]");
    return true;
}

(:test)
function samplesAfterSavingLeaveTheSessionAlone(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);
    trace.rideThenLift();

    controller.save();
    trace.rideOff();

    Test.assertEqual(session.callLog(), "[start, stop, save]");
    return true;
}

(:test)
function manualTogglesPauseAndResumeLikeDetection(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    var listener = new FakeRecordingListener();
    controller.setListener(listener);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.segment(60, -1500, 25);
    controller.toggle();
    Test.assertEqual(controller.getState(), Detection.STATE_UPLIFT);
    Test.assertEqual(controller.isRecording(), false);
    controller.toggle();

    Test.assertEqual(session.callLog(), "[start, stop, start, addLap]");
    Test.assertEqual(listener.eventLog(), "[runEnded, runStarted]");
    Test.assertEqual(controller.getState(), Detection.STATE_RUN);
    Test.assertEqual(controller.isRecording(), true);
    return true;
}

(:test)
function detectionCarriesOnAfterAManualToggle(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    controller.toggle();
    trace.segment(60, 1800, 9);

    Test.assertEqual(session.callLog(), "[start, stop, start, addLap, stop]");
    Test.assertEqual(controller.getState(), Detection.STATE_UPLIFT);
    return true;
}

(:test)
function toggleAfterSavingLeavesTheSessionAlone(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    controller.save();

    controller.toggle();

    Test.assertEqual(session.callLog(), "[start, stop, save]");
    return true;
}

(:test)
function runEndAndRunStartAreAnnounced(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    var listener = new FakeRecordingListener();
    controller.setListener(listener);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    Test.assertEqual(listener.eventLog(), "[runEnded]");
    trace.rideOff();
    Test.assertEqual(listener.eventLog(), "[runEnded, runStarted]");
    return true;
}

(:test)
function settingsChangeOnUpliftKeepsTheStateAndTheSession(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);
    trace.rideThenLift();

    var config = new DetectorConfig();
    config.holdTimeS = 30.0;
    controller.setDetectorConfig(config);

    Test.assertEqual(controller.getState(), Detection.STATE_UPLIFT);
    trace.segment(60, 1800, 9);
    Test.assertEqual(session.callLog(), "[start, stop]");
    return true;
}

(:test)
function settingsChangeWhileRidingAppliesToTheNextLift(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);
    trace.segment(60, -1500, 25);

    var config = new DetectorConfig();
    config.holdTimeS = 90.0;
    controller.setDetectorConfig(config);

    trace.segment(60, 1800, 9);
    Test.assertEqual(controller.getState(), Detection.STATE_RUN);
    trace.segment(60, 1800, 9);
    Test.assertEqual(controller.getState(), Detection.STATE_UPLIFT);
    Test.assertEqual(session.callLog(), "[start, stop]");
    return true;
}

(:test)
function runEndCarriesTheFinishedRunsStats(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    var listener = new FakeRecordingListener();
    controller.setListener(listener);
    controller.begin();
    var trace = new ControllerTrace(controller);

    // 60 s at 25 km/h dropping 1,500 m/h is 25 m of descent.
    trace.rideThenLift();

    var run = listener.endedRun as RunStats;
    Test.assertEqual(run.number, 1);
    DetectorTrace.assertNear(run.durationMs.toFloat(), 60000.0, 4000.0, "run duration");
    DetectorTrace.assertNear(run.verticalDropM, 25.0, 1.5, "run vertical drop");
    DetectorTrace.assertNear(run.maxSpeedMps, 25.0 / 3.6, 0.01, "run max speed");
    return true;
}

(:test)
function finishedRunsArePassedThrough(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);
    Test.assertEqual(controller.getFinishedRuns().size(), 0);

    // 60 s at 25 km/h is ~417 m.
    trace.rideThenLift();

    var runs = controller.getFinishedRuns();
    Test.assertEqual(runs.size(), 1);
    Test.assertEqual(runs[0].number, 1);
    DetectorTrace.assertNear(runs[0].distanceM, 417.0, 30.0, "run distance");
    return true;
}

(:test)
function sessionStatsCoverEveryRun(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = ControllerTrace.newController(session);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    trace.rideOff();
    controller.save();

    var stats = controller.getSessionStats();
    Test.assertEqual(stats.runCount, 2);
    DetectorTrace.assertNear(stats.totalDescentM, 37.5, 2.5, "total descent");
    DetectorTrace.assertNear(stats.rideTimeMs.toFloat(), 87000.0, 7000.0, "ride time");
    return true;
}
