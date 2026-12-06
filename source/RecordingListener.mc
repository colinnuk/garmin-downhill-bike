import Toybox.Lang;

// Hears about runs ending and starting (automatically or manually), so the UI
// can alert the rider. The default does nothing.
class RecordingListener {

    function initialize() {
    }

    // The finished run's stats, with the uplift hold window already rolled back.
    function onRunEnded(run as RunStats) as Void {
    }

    function onRunStarted() as Void {
    }
}
