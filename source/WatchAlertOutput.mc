import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Alerts on the watch: vibration, plus the run-end popup over the data screens.
class WatchAlertOutput extends AlertOutput {

    // The run-end popup, while it's up.
    private var _popup as RunEndView? = null;

    function initialize() {
        AlertOutput.initialize();
    }

    // Two long pulses, then the popup. A run that ends while the last popup is
    // still up replaces its stats rather than stacking a second popup.
    function runEnded(run as RunStats) as Void {
        buzz([
            new Attention.VibeProfile(100, 400),
            new Attention.VibeProfile(0, 200),
            new Attention.VibeProfile(100, 400)
        ] as Array<Attention.VibeProfile>);
        var popup = _popup;
        if (popup != null && popup.isOpen()) {
            popup.showRun(run);
        } else {
            popup = new RunEndView(run);
            _popup = popup;
            WatchUi.pushView(popup, new RunEndDelegate(popup), WatchUi.SLIDE_UP);
        }
    }

    function runStarted() as Void {
        buzz([new Attention.VibeProfile(75, 200)] as Array<Attention.VibeProfile>);
    }

    // Respects the watch's own vibration setting.
    private function buzz(pattern as Array<Attention.VibeProfile>) as Void {
        if ((Attention has :vibrate) && System.getDeviceSettings().vibrateOn) {
            Attention.vibrate(pattern);
        }
    }
}
