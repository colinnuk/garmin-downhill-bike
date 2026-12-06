import Toybox.Lang;
import Toybox.Test;

(:test)
function beginStartsTheSession(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = new RecordingController(session);

    controller.begin();

    Test.assertEqual(session.callLog(), "[start]");
    Test.assertEqual(controller.isRecording(), true);
    return true;
}

(:test)
function saveStopsTheTimerThenSaves(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = new RecordingController(session);
    controller.begin();

    controller.save();

    Test.assertEqual(session.callLog(), "[start, stop, save]");
    Test.assertEqual(controller.isRecording(), false);
    return true;
}

(:test)
function discardStopsTheTimerThenDiscards(logger as Logger) as Boolean {
    var session = new FakeActivitySession();
    var controller = new RecordingController(session);
    controller.begin();

    controller.discard();

    Test.assertEqual(session.callLog(), "[start, stop, discard]");
    Test.assertEqual(controller.isRecording(), false);
    return true;
}
