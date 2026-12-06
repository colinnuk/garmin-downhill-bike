import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Run-end popup: run #, duration, vertical drop and max speed. Closes on any
// button press or touch, or by itself after a timeout.
class RunEndView extends WatchUi.View {

    private const TIMEOUT_MS = 8000;

    private var _run as RunStats;
    private var _timeout as Timer.Timer;
    private var _open as Boolean = true;
    private var _titleFormat as String;

    function initialize(run as RunStats) {
        View.initialize();
        _run = run;
        _timeout = new Timer.Timer();
        _titleFormat = WatchUi.loadResource(Rez.Strings.RunEndTitle) as String;
    }

    function onShow() as Void {
        _timeout.start(method(:dismiss), TIMEOUT_MS, false);
    }

    function onHide() as Void {
        _timeout.stop();
    }

    // Shows another finished run and restarts the timeout.
    function showRun(run as RunStats) as Void {
        _run = run;
        _timeout.stop();
        _timeout.start(method(:dismiss), TIMEOUT_MS, false);
        WatchUi.requestUpdate();
    }

    function isOpen() as Boolean {
        return _open;
    }

    // Back to the data screen underneath. Safe to call more than once.
    function dismiss() as Void {
        if (!_open) {
            return;
        }
        _open = false;
        _timeout.stop();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    // Title, run time across the middle, then vertical drop and max speed.
    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var settings = System.getDeviceSettings();
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_ORANGE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 14 / 100, Graphics.FONT_SMALL, Lang.format(_titleFormat, [_run.number]), center);

        StatsGrid.drawField(dc, w / 2, h * 33 / 100, DisplayUnits.durationText(_run.durationMs), "run time");

        StatsGrid.drawDividers(dc, h * 52 / 100, h * 86 / 100);
        StatsGrid.drawField(dc, w * 30 / 100, h * 64 / 100,
            DisplayUnits.elevationText(_run.verticalDropM, settings.elevationUnits),
            "drop " + DisplayUnits.elevationLabel(settings.elevationUnits));
        StatsGrid.drawField(dc, w * 70 / 100, h * 64 / 100,
            DisplayUnits.speedText(_run.maxSpeedMps, settings.distanceUnits),
            "max " + DisplayUnits.speedLabel(settings.distanceUnits));
    }
}

// Any button or touch closes the popup and goes no further, so the press isn't
// also taken as START (menu) or BACK (RUN/UPLIFT toggle) on the screen beneath.
class RunEndDelegate extends WatchUi.InputDelegate {

    private var _view as RunEndView;

    function initialize(view as RunEndView) {
        InputDelegate.initialize();
        _view = view;
    }

    function onKey(keyEvent as WatchUi.KeyEvent) as Boolean {
        _view.dismiss();
        return true;
    }

    function onTap(clickEvent as WatchUi.ClickEvent) as Boolean {
        _view.dismiss();
        return true;
    }

    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        _view.dismiss();
        return true;
    }
}
