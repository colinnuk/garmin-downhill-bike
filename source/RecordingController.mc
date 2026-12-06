import Toybox.Lang;

// Owns the activity lifecycle: begin, then save or discard. Pauses the timer
// while the detector says the rider is on uplift.
class RecordingController {

    private var _session as ActivitySession;
    private var _detector as UpliftDetector;
    private var _listener as RecordingListener;
    // Between begin and save/discard.
    private var _active as Boolean = false;

    function initialize(session as ActivitySession, detector as UpliftDetector) {
        _session = session;
        _detector = detector;
        _listener = new RecordingListener();
    }

    function setListener(listener as RecordingListener) as Void {
        _listener = listener;
    }

    function begin() as Void {
        _active = true;
        _session.start();
    }

    // Fed about once per second while recording, including while the timer is paused.
    function addSample(timestampMs as Number, altitudeM as Float?, speedMps as Float?, hr as Number?) as Void {
        if (!_active) {
            return;
        }
        var transition = _detector.addSample(timestampMs, altitudeM, speedMps, hr);
        if (transition == Detection.TRANSITION_RUN_ENDED) {
            _session.stop();
            _listener.onRunEnded(_detector.getRunStats());
        } else if (transition == Detection.TRANSITION_RUN_STARTED) {
            // Each run after the first is a new lap; the first run is the session's opening lap.
            _session.start();
            _session.addLap();
            _listener.onRunStarted();
        }
    }

    function getState() as Detection.State {
        return _detector.getState();
    }

    // The run in progress while riding; the last finished run while on uplift.
    function getRunStats() as RunStats {
        return _detector.getRunStats();
    }

    function getSessionStats() as SessionStats {
        return _detector.getSessionStats();
    }

    // ActivityRecording only saves a stopped session.
    function save() as Void {
        _active = false;
        stopTimer();
        _session.save();
    }

    function discard() as Void {
        _active = false;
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
