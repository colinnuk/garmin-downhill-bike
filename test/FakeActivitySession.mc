import Toybox.Lang;

// Records the calls the recording controller makes, so tests can assert on
// the sequence instead of touching ActivityRecording.
(:test)
class FakeActivitySession extends ActivitySession {

    var calls as Array<String> = [] as Array<String>;
    private var _recording as Boolean = false;

    function initialize() {
        ActivitySession.initialize();
    }

    function start() as Void {
        calls.add("start");
        _recording = true;
    }

    function stop() as Void {
        calls.add("stop");
        _recording = false;
    }

    function addLap() as Void {
        calls.add("addLap");
    }

    function save() as Void {
        calls.add("save");
    }

    function discard() as Void {
        calls.add("discard");
    }

    function isRecording() as Boolean {
        return _recording;
    }

    function callLog() as String {
        return calls.toString();
    }
}
