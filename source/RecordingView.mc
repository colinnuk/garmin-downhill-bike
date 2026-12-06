import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Basic data screen while recording: current speed and the activity timer.
class RecordingView extends WatchUi.View {

    private var _refresh as Timer.Timer;

    function initialize() {
        View.initialize();
        _refresh = new Timer.Timer();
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
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var units = System.getDeviceSettings().distanceUnits;
        var info = Activity.getActivityInfo();
        var speed = null as Float?;
        var timerMs = 0;
        if (info != null) {
            speed = info.currentSpeed;
            var timerTime = info.timerTime;
            if (timerTime != null) {
                timerMs = timerTime;
            }
        }

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - dc.getFontHeight(Graphics.FONT_NUMBER_MEDIUM) / 2, Graphics.FONT_NUMBER_MEDIUM,
            DisplayUnits.speedText(speed, units),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx, cy + dc.getFontHeight(Graphics.FONT_XTINY) / 2, Graphics.FONT_XTINY,
            DisplayUnits.speedLabel(units),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx, cy + dc.getFontHeight(Graphics.FONT_NUMBER_MILD) * 3 / 2, Graphics.FONT_NUMBER_MILD,
            DisplayUnits.durationText(timerMs),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
