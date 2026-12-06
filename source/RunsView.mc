import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Runs data screen: finished runs, newest first, as "#7  3:42  1.24 km", as
// many as fit the screen. "No runs yet" until the first run finishes.
class RunsView extends WatchUi.View {

    // Title and the rule under it, above the run rows.
    private const HEADER_ROWS = 2;

    private var _controller as RecordingController;
    private var _refresh as Timer.Timer;
    private var _title as String;
    private var _noRuns as String;
    private var _rows as Array<ScreenRows.Row>?;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize(controller as RecordingController) {
        View.initialize();
        _controller = controller;
        _refresh = new Timer.Timer();
        _title = WatchUi.loadResource(Rez.Strings.RunsTitle) as String;
        _noRuns = WatchUi.loadResource(Rez.Strings.NoRunsYet) as String;
    }

    function onLayout(dc as Dc) as Void {
        var header = [
            ScreenRows.text(ScreenRows.TITLE_FONTS, [_title]),
            ScreenRows.divider()
        ] as Array<ScreenRows.Row>;
        var runRow = ScreenRows.text(ScreenRows.UNIT_FONTS, ["#88  88:88  88.88 mi"]);
        var count = ScreenRows.mostRows(dc, header, runRow);
        if (count < 1) {
            count = 1;
        }
        var rows = header;
        for (var i = 0; i < count; i++) {
            rows.add(runRow);
        }
        _rows = rows;
        _slots = ScreenRows.fit(dc, rows);
    }

    function onShow() as Void {
        _refresh.start(method(:onRefresh), 1000, true);
    }

    function onHide() as Void {
        _refresh.stop();
    }

    function onRefresh() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        if (_slots == null) {
            onLayout(dc);
        }
        var slots = _slots as Array<ScreenLayout.Slot>;
        var rows = _rows as Array<ScreenRows.Row>;
        var units = System.getDeviceSettings().distanceUnits;
        var runs = RunList.latest(_controller.getFinishedRuns(), rows.size() - HEADER_ROWS);

        ScreenRows.clear(dc);
        ScreenRows.drawText(dc, rows[0], slots[0], _title, Graphics.COLOR_WHITE);
        ScreenRows.drawRule(dc, slots[1]);
        if (runs.size() == 0) {
            // Midway down the run rows.
            var first = slots[HEADER_ROWS];
            var last = slots[slots.size() - 1];
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(dc.getWidth() / 2, (first.y + last.y) / 2, ScreenRows.fontFor(rows[HEADER_ROWS], first),
                _noRuns, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }
        for (var i = 0; i < runs.size(); i++) {
            var run = runs[i];
            var row = HEADER_ROWS + i;
            ScreenRows.drawText(dc, rows[row], slots[row],
                "#" + run.number + "  " + DisplayUnits.durationText(run.durationMs) + "  "
                    + DisplayUnits.distanceText(run.distanceM, units) + " " + DisplayUnits.distanceLabel(units),
                Graphics.COLOR_WHITE);
        }
    }
}
