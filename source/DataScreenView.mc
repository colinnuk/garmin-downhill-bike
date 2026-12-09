import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.UserProfile;
import Toybox.WatchUi;

// A data screen from the rider's screen list: a header and a layout of fields, laid
// out by DataScreenRows and filled from the DataFields catalogue every second.
class DataScreenView extends WatchUi.View {

    private var _controller as RecordingController;
    private var _name as String;
    private var _plan as DataScreenRows.Plan;
    private var _runText as String;
    private var _upliftText as String;
    private var _refresh as Timer.Timer;
    private var _zones as Array<Number>?;
    private var _slots as Array<ScreenLayout.Slot>?;

    // screen: a ScreenConfig entry of type DATA.
    function initialize(controller as RecordingController, screen as ScreenConfig.Screen) {
        View.initialize();
        _controller = controller;
        _name = ScreenConfig.nameOf(screen);
        _refresh = new Timer.Timer();
        _runText = WatchUi.loadResource(Rez.Strings.StateRun) as String;
        _upliftText = WatchUi.loadResource(Rez.Strings.StateUplift) as String;
        _plan = DataScreenRows.build(ScreenConfig.headerOf(screen), ScreenConfig.layoutOf(screen),
            ScreenConfig.fieldsOf(screen), _name, [_runText, _upliftText] as Array<String>);
    }

    function onLayout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _plan.rows);
    }

    function onShow() as Void {
        // Cycling zones, else the default zones (as for max HR).
        _zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_BIKING);
        if (_zones == null || _zones.size() == 0) {
            _zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC);
        }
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
        var plan = _plan;
        var rows = plan.rows;
        var inputs = DataFields.read(_controller, _zones);
        var formatted = [] as Array<Array<String or Graphics.ColorType> >;
        for (var i = 0; i < plan.fields.size(); i++) {
            formatted.add(DataFields.format(plan.fields[i] as DataFields.Field, inputs));
        }

        ScreenRows.clear(dc);
        for (var i = 0; i < rows.size(); i++) {
            var role = plan.roles[i];
            var slotFields = plan.slotFields[i];
            if (role == DataScreenRows.ROLE_BADGE) {
                var uplift = _controller.getState() == Detection.STATE_UPLIFT;
                ScreenRows.drawBadge(dc, rows[i], slots[i], uplift ? _upliftText : _runText,
                    uplift ? Graphics.COLOR_ORANGE : Graphics.COLOR_GREEN);
            } else if (role == DataScreenRows.ROLE_CLOCK) {
                ScreenRows.drawText(dc, rows[i], slots[i],
                    DisplayUnits.timeOfDayText(inputs.clockHour, inputs.clockMinute, inputs.is24Hour),
                    Graphics.COLOR_WHITE);
            } else if (role == DataScreenRows.ROLE_TITLE) {
                ScreenRows.drawText(dc, rows[i], slots[i], DataScreenRows.titleText(_name), Graphics.COLOR_WHITE);
            } else if (role == DataScreenRows.ROLE_HERO) {
                var hero = formatted[slotFields[0]];
                ScreenRows.drawText(dc, rows[i], slots[i], hero[0] as String, hero[2] as Graphics.ColorType);
            } else if (role == DataScreenRows.ROLE_UNIT) {
                var unit = formatted[slotFields[0]];
                ScreenRows.drawText(dc, rows[i], slots[i], unit[1] as String, unit[3] as Graphics.ColorType);
            } else if (role == DataScreenRows.ROLE_DIVIDER) {
                var last = plan.lastLabels;
                ScreenRows.drawDivider(dc, slots[i], rows[last], slots[last]);
            } else if (role == DataScreenRows.ROLE_RULE) {
                ScreenRows.drawRule(dc, slots[i]);
            } else if (role == DataScreenRows.ROLE_VALUES) {
                // The labels row below is drawn with it.
                var left = formatted[slotFields[0]];
                var right = formatted[slotFields[1]];
                ScreenRows.drawColoredFields(dc, rows[i], slots[i], rows[i + 1], slots[i + 1],
                    [left[0], right[0]] as Array<String>, [left[1], right[1]] as Array<String>,
                    [left[2], right[2]] as Array<Graphics.ColorType>,
                    [left[3], right[3]] as Array<Graphics.ColorType>);
            }
        }
    }
}
