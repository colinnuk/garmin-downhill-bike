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
    private var _rows as Array<ScreenRows.Row>;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize(run as RunStats) {
        View.initialize();
        _run = run;
        _timeout = new Timer.Timer();
        _titleFormat = WatchUi.loadResource(Rez.Strings.RunEndTitle) as String;
        _rows = [
            ScreenRows.text(ScreenRows.TITLE_FONTS, [Lang.format(_titleFormat, [888])]),
            ScreenRows.text(ScreenRows.VALUE_FONTS, ["8:88:88"]),
            ScreenRows.text(ScreenRows.LABEL_FONTS, ["run time"]),
            ScreenRows.divider(),
            ScreenRows.pair(ScreenRows.VALUE_FONTS, "8888", "888.8"),
            ScreenRows.pair(ScreenRows.LABEL_FONTS, "drop ft", "max km/h")
        ] as Array<ScreenRows.Row>;
    }

    function onLayout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _rows);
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
        if (_slots == null) {
            onLayout(dc);
        }
        var slots = _slots as Array<ScreenLayout.Slot>;
        var rows = _rows;
        var settings = System.getDeviceSettings();

        ScreenRows.clear(dc);
        ScreenRows.drawText(dc, rows[0], slots[0], Lang.format(_titleFormat, [_run.number]), Graphics.COLOR_ORANGE);
        ScreenRows.drawText(dc, rows[1], slots[1], DisplayUnits.durationText(_run.durationMs), Graphics.COLOR_WHITE);
        ScreenRows.drawText(dc, rows[2], slots[2], "run time", Graphics.COLOR_LT_GRAY);
        ScreenRows.drawDivider(dc, slots[3], rows[5], slots[5]);
        ScreenRows.drawFields(dc, rows[4], slots[4], rows[5], slots[5],
            [DisplayUnits.elevationText(_run.verticalDropM, settings.elevationUnits),
                DisplayUnits.speedText(_run.maxSpeedMps, settings.distanceUnits)] as Array<String>,
            ["drop " + DisplayUnits.elevationLabel(settings.elevationUnits),
                "max " + DisplayUnits.speedLabel(settings.distanceUnits)] as Array<String>);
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
