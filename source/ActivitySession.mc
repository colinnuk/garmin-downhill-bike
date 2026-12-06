import Toybox.Lang;

// The activity being recorded, as the recording controller sees it.
// GarminActivitySession records for real; tests substitute a fake.
class ActivitySession {

    function initialize() {
    }

    // Starts or resumes the activity timer.
    function start() as Void {
    }

    // Pauses the activity timer; the session stays open.
    function stop() as Void {
    }

    function addLap() as Void {
    }

    // Writes the activity. Call only once the session is stopped.
    function save() as Void {
    }

    // Throws the activity away. Call only once the session is stopped.
    function discard() as Void {
    }

    function isRecording() as Boolean {
        return false;
    }
}
