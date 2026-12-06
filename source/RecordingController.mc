import Toybox.Lang;

// Owns the activity lifecycle: begin, then save or discard.
class RecordingController {

    private var _session as ActivitySession;

    function initialize(session as ActivitySession) {
        _session = session;
    }

    function begin() as Void {
        _session.start();
    }

    // ActivityRecording only saves a stopped session.
    function save() as Void {
        stopTimer();
        _session.save();
    }

    function discard() as Void {
        stopTimer();
        _session.discard();
    }

    function isRecording() as Boolean {
        return _session.isRecording();
    }

    private function stopTimer() as Void {
        if (_session.isRecording()) {
            _session.stop();
        }
    }
}
