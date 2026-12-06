import Toybox.Lang;

// Records the run events the recording controller announces.
(:test)
class FakeRecordingListener extends RecordingListener {

    var events as Array<String> = [] as Array<String>;

    function initialize() {
        RecordingListener.initialize();
    }

    function onRunEnded() as Void {
        events.add("runEnded");
    }

    function onRunStarted() as Void {
        events.add("runStarted");
    }

    function eventLog() as String {
        return events.toString();
    }
}
