import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Shared drawing for the stats screens: value-over-label fields in a two-column grid.
module StatsGrid {

    // A horizontal rule at top and a vertical one splitting the columns down to bottom.
    function drawDividers(dc as Dc, top as Number, bottom as Number) as Void {
        var w = dc.getWidth();
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w * 15 / 100, top, w * 85 / 100, top);
        dc.drawLine(w / 2, top, w / 2, bottom);
    }

    // A value centred on (x, y) with its label beneath.
    function drawField(dc as Dc, x as Number, y as Number, value as String, label as String) as Void {
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, Graphics.FONT_NUMBER_MILD, value, center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y + dc.getHeight() * 11 / 100, Graphics.FONT_XTINY, label, center);
    }

    // Title, then runs and total descent above max speed and ride time.
    function drawSession(dc as Dc, title as String, stats as SessionStats) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var settings = System.getDeviceSettings();
        var left = w * 30 / 100;
        var right = w * 70 / 100;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, h * 14 / 100, Graphics.FONT_SMALL, title,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w * 10 / 100, h * 56 / 100, w * 90 / 100, h * 56 / 100);
        drawDividers(dc, h * 24 / 100, h * 86 / 100);

        drawField(dc, left, h * 34 / 100, stats.runCount.toString(), "runs");
        drawField(dc, right, h * 34 / 100,
            DisplayUnits.elevationText(stats.totalDescentM, settings.elevationUnits),
            "descent " + DisplayUnits.elevationLabel(settings.elevationUnits));
        drawField(dc, left, h * 65 / 100,
            DisplayUnits.speedText(stats.maxSpeedMps, settings.distanceUnits),
            "max " + DisplayUnits.speedLabel(settings.distanceUnits));
        drawField(dc, right, h * 65 / 100, DisplayUnits.durationText(stats.rideTimeMs), "ride time");
    }
}
