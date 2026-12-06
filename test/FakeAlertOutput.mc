import Toybox.Lang;

// Records the alerts the rider would get, instead of vibrating and showing a popup.
(:test)
class FakeAlertOutput extends AlertOutput {

    var alerts as Array<String> = [] as Array<String>;
    // The run the last run-end popup showed.
    var shownRun as RunStats? = null;

    function initialize() {
        AlertOutput.initialize();
    }

    function runEnded(run as RunStats) as Void {
        shownRun = run;
        alerts.add("runEnded");
    }

    function runStarted() as Void {
        alerts.add("runStarted");
    }

    function alertLog() as String {
        return alerts.toString();
    }
}
