import Toybox.Application;
import Toybox.Lang;

// How the rider is alerted. The production output vibrates and shows the run-end
// popup (WatchAlertOutput); tests use a fake. The default does nothing.
class AlertOutput {

    function initialize() {
    }

    // Vibrate and show the finished run's stats.
    function runEnded(run as RunStats) as Void {
    }

    // A short vibration.
    function runStarted() as Void {
    }
}

// Alerts the rider when a run ends or starts, unless the runAlerts setting is off.
class RunAlerts extends RecordingListener {

    private var _output as AlertOutput;
    private var _enabled as Boolean;

    function initialize(output as AlertOutput, enabled as Boolean) {
        RecordingListener.initialize();
        _output = output;
        _enabled = enabled;
    }

    // The runAlerts setting; on unless it's explicitly false.
    static function enabledSetting(value as Object?) as Boolean {
        if (value instanceof Boolean) {
            return value as Boolean;
        }
        return true;
    }

    static function loadSetting() as Boolean {
        return enabledSetting(Properties.getValue("runAlerts"));
    }

    function setEnabled(enabled as Boolean) as Void {
        _enabled = enabled;
    }

    function onRunEnded(run as RunStats) as Void {
        if (_enabled) {
            _output.runEnded(run);
        }
    }

    function onRunStarted() as Void {
        if (_enabled) {
            _output.runStarted();
        }
    }
}
