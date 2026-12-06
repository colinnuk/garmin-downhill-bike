import Toybox.Lang;
import Toybox.Test;

(:test)
function runEndAndRunStartAlertTheRider(logger as Logger) as Boolean {
    var output = new FakeAlertOutput();
    var controller = ControllerTrace.newController(new FakeActivitySession());
    controller.setListener(new RunAlerts(output, true));
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    Test.assertEqual(output.alertLog(), "[runEnded]");
    trace.rideOff();
    Test.assertEqual(output.alertLog(), "[runEnded, runStarted]");
    return true;
}

(:test)
function runEndPopupShowsTheFinishedRun(logger as Logger) as Boolean {
    var output = new FakeAlertOutput();
    var controller = ControllerTrace.newController(new FakeActivitySession());
    controller.setListener(new RunAlerts(output, true));
    controller.begin();

    // 60 s at 25 km/h dropping 1,500 m/h is 25 m of descent.
    new ControllerTrace(controller).rideThenLift();

    var run = output.shownRun as RunStats;
    Test.assertEqual(run.number, 1);
    DetectorTrace.assertNear(run.durationMs.toFloat(), 60000.0, 4000.0, "run duration");
    DetectorTrace.assertNear(run.verticalDropM, 25.0, 1.5, "run vertical drop");
    DetectorTrace.assertNear(run.maxSpeedMps, 25.0 / 3.6, 0.01, "run max speed");
    return true;
}

(:test)
function manualTogglesAlertLikeDetection(logger as Logger) as Boolean {
    var output = new FakeAlertOutput();
    var controller = ControllerTrace.newController(new FakeActivitySession());
    controller.setListener(new RunAlerts(output, true));
    controller.begin();
    new ControllerTrace(controller).segment(60, -1500, 25);

    controller.toggle();
    controller.toggle();

    Test.assertEqual(output.alertLog(), "[runEnded, runStarted]");
    return true;
}

(:test)
function alertsOffMeansNoVibrationOrPopup(logger as Logger) as Boolean {
    var output = new FakeAlertOutput();
    var controller = ControllerTrace.newController(new FakeActivitySession());
    controller.setListener(new RunAlerts(output, false));
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    trace.rideOff();

    Test.assertEqual(output.alertLog(), "[]");
    return true;
}

(:test)
function switchingAlertsTakesEffectLive(logger as Logger) as Boolean {
    var output = new FakeAlertOutput();
    var controller = ControllerTrace.newController(new FakeActivitySession());
    var alerts = new RunAlerts(output, true);
    controller.setListener(alerts);
    controller.begin();
    var trace = new ControllerTrace(controller);

    trace.rideThenLift();
    alerts.setEnabled(false);
    trace.rideOff();
    Test.assertEqual(output.alertLog(), "[runEnded]");

    alerts.setEnabled(true);
    trace.segment(60, 1800, 9);
    Test.assertEqual(output.alertLog(), "[runEnded, runEnded]");
    return true;
}

(:test)
function runAlertsSettingDefaultsToOn(logger as Logger) as Boolean {
    Test.assertEqual(RunAlerts.enabledSetting(true), true);
    Test.assertEqual(RunAlerts.enabledSetting(false), false);
    Test.assertEqual(RunAlerts.enabledSetting(null), true);
    Test.assertEqual(RunAlerts.enabledSetting("no"), true);
    return true;
}
