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
    private var _rows as Array<ScreenRows.Row>;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize(controller as RecordingController) {
        View.initialize();
        _controller = controller;
        _refresh = new Timer.Timer();
        _runText = WatchUi.loadResource(Rez.Strings.StateRun) as String;
        _upliftText = WatchUi.loadResource(Rez.Strings.StateUplift) as String;
        _rows = [
            ScreenRows.badge(ScreenRows.LABEL_FONTS, [_runText, _upliftText]),
            ScreenRows.text(ScreenRows.HERO_FONTS, ["88.8"]),
            ScreenRows.text(ScreenRows.UNIT_FONTS, ["km/h"]),
            ScreenRows.divider(),
            ScreenRows.pair(ScreenRows.VALUE_FONTS, "8:88:88", "8888"),
            ScreenRows.pair(ScreenRows.LABEL_FONTS, "run time", "drop ft")
        ] as Array<ScreenRows.Row>;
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

    function onLayout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _rows);
    }

    function onUpdate(dc as Dc) as Void {
        if (_slots == null) {
            onLayout(dc);
        }
        var slots = _slots as Array<ScreenLayout.Slot>;
        var rows = _rows;
        var settings = System.getDeviceSettings();
        var info = Activity.getActivityInfo();
        var speed = info != null ? info.currentSpeed : null;
        var run = _controller.getRunStats();
        var uplift = _controller.getState() == Detection.STATE_UPLIFT;

        ScreenRows.clear(dc);
        ScreenRows.drawBadge(dc, rows[0], slots[0], uplift ? _upliftText : _runText,
            uplift ? Graphics.COLOR_ORANGE : Graphics.COLOR_GREEN);
        ScreenRows.drawText(dc, rows[1], slots[1], DisplayUnits.speedText(speed, settings.distanceUnits),
            Graphics.COLOR_WHITE);
        ScreenRows.drawText(dc, rows[2], slots[2], DisplayUnits.speedLabel(settings.distanceUnits),
            Graphics.COLOR_LT_GRAY);
        ScreenRows.drawDivider(dc, slots[3], rows[5], slots[5]);
        ScreenRows.drawFields(dc, rows[4], slots[4], rows[5], slots[5],
            [DisplayUnits.durationText(run.durationMs),
                DisplayUnits.elevationText(run.verticalDropM, settings.elevationUnits)] as Array<String>,
            ["run time", "drop " + DisplayUnits.elevationLabel(settings.elevationUnits)] as Array<String>);
    }
}
