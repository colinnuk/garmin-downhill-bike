import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Session totals, shared by the Session data screen and the summary after Save:
// title, then runs and total descent above max speed and ride time.
class SessionScreen {

    private var _title as String;
    private var _rows as Array<ScreenRows.Row>;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize(title as String) {
        _title = title;
        _rows = [
            ScreenRows.text(ScreenRows.TITLE_FONTS, [title]),
            ScreenRows.divider(),
            ScreenRows.pair(ScreenRows.VALUE_FONTS, "888", "88888"),
            ScreenRows.pair(ScreenRows.LABEL_FONTS, "runs", "descent ft"),
            ScreenRows.divider(),
            ScreenRows.pair(ScreenRows.VALUE_FONTS, "888.8", "88:88:88"),
            ScreenRows.pair(ScreenRows.LABEL_FONTS, "max km/h", "ride time")
        ] as Array<ScreenRows.Row>;
    }

    function layout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _rows);
    }

    function draw(dc as Dc, stats as SessionStats) as Void {
        if (_slots == null) {
            layout(dc);
        }
        var slots = _slots as Array<ScreenLayout.Slot>;
        var rows = _rows;
        var settings = System.getDeviceSettings();

        ScreenRows.clear(dc);
        ScreenRows.drawText(dc, rows[0], slots[0], _title, Graphics.COLOR_WHITE);
        ScreenRows.drawDivider(dc, slots[1], rows[6], slots[6]);
        ScreenRows.drawFields(dc, rows[2], slots[2], rows[3], slots[3],
            [stats.runCount.toString(),
                DisplayUnits.elevationText(stats.totalDescentM, settings.elevationUnits)] as Array<String>,
            ["runs", "descent " + DisplayUnits.elevationLabel(settings.elevationUnits)] as Array<String>);
        ScreenRows.drawRule(dc, slots[4]);
        ScreenRows.drawFields(dc, rows[5], slots[5], rows[6], slots[6],
            [DisplayUnits.speedText(stats.maxSpeedMps, settings.distanceUnits),
                DisplayUnits.durationText(stats.rideTimeMs)] as Array<String>,
            ["max " + DisplayUnits.speedLabel(settings.distanceUnits), "ride time"] as Array<String>);
    }
}
