import Toybox.Lang;

// Records the run events the recording controller announces.
(:test)
class FakeRecordingListener extends RecordingListener {

    var events as Array<String> = [] as Array<String>;
    // The stats the last run-ended event carried.
    var endedRun as RunStats? = null;

    function initialize() {
        RecordingListener.initialize();
    }

    function onRunEnded(run as RunStats) as Void {
        endedRun = run;
        events.add("runEnded");
    }

    function onRunStarted() as Void {
        events.add("runStarted");
    }

    function eventLog() as String {
        return events.toString();
    }
}
