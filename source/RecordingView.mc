import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Basic data screen while recording: RUN/UPLIFT badge, current speed and the activity timer.
class RecordingView extends WatchUi.View {

    private var _controller as RecordingController;
    private var _refresh as Timer.Timer;
    private var _runText as String;
    private var _upliftText as String;

    function initialize(controller as RecordingController) {
        View.initialize();
        _controller = controller;
        _refresh = new Timer.Timer();
        _runText = WatchUi.loadResource(Rez.Strings.StateRun) as String;
        _upliftText = WatchUi.loadResource(Rez.Strings.StateUplift) as String;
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

        drawStateBadge(dc, cx, dc.getHeight() * 15 / 100);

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

    // Green RUN or orange UPLIFT pill, centred on (cx, cy).
    private function drawStateBadge(dc as Dc, cx as Number, cy as Number) as Void {
        var uplift = _controller.getState() == Detection.STATE_UPLIFT;
        var text = uplift ? _upliftText : _runText;
        var font = Graphics.FONT_XTINY;
        var h = dc.getFontHeight(font);
        var w = dc.getTextWidthInPixels(text, font) + h;
        dc.setColor(uplift ? Graphics.COLOR_ORANGE : Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - w / 2, cy - h / 2, w, h, h / 2);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy, font, text, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
