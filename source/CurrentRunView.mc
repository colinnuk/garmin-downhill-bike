import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

// Current Run data screen: RUN/UPLIFT badge, current speed, run time and run vertical
// drop. On uplift the run fields show the run just finished.
class CurrentRunView extends WatchUi.View {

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
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var settings = System.getDeviceSettings();
        var info = Activity.getActivityInfo();
        var speed = info != null ? info.currentSpeed : null;
        var run = _controller.getRunStats();
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        drawStateBadge(dc, cx, h * 15 / 100);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 37 / 100, Graphics.FONT_NUMBER_MEDIUM,
            DisplayUnits.speedText(speed, settings.distanceUnits), center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 53 / 100, Graphics.FONT_TINY, DisplayUnits.speedLabel(settings.distanceUnits), center);

        StatsGrid.drawDividers(dc, h * 62 / 100, h * 90 / 100);
        StatsGrid.drawField(dc, w * 32 / 100, h * 72 / 100,
            DisplayUnits.durationText(run.durationMs), "run time");
        StatsGrid.drawField(dc, w * 68 / 100, h * 72 / 100,
            DisplayUnits.elevationText(run.verticalDropM, settings.elevationUnits),
            "drop " + DisplayUnits.elevationLabel(settings.elevationUnits));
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
