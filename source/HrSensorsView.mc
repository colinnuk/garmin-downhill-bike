import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.UserProfile;
import Toybox.WatchUi;

// HR & Sensors data screen: time of day, HR with its zone, and power and
// cadence ("--" when no sensor is giving a reading).
class HrSensorsView extends WatchUi.View {

    private var _refresh as Timer.Timer;
    private var _zones as Array<Number>?;
    private var _rows as Array<ScreenRows.Row>;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize() {
        View.initialize();
        _refresh = new Timer.Timer();
        _rows = [
            ScreenRows.text(ScreenRows.TITLE_FONTS, ["12:88"]),
            ScreenRows.text(ScreenRows.HERO_FONTS, ["888"]),
            ScreenRows.text(ScreenRows.UNIT_FONTS, ["bpm  Z5"]),
            ScreenRows.divider(),
            ScreenRows.pair(ScreenRows.VALUE_FONTS, "8888", "888"),
            ScreenRows.pair(ScreenRows.LABEL_FONTS, "W", "rpm")
        ] as Array<ScreenRows.Row>;
    }

    function onLayout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _rows);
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
        var rows = _rows;
        var info = Activity.getActivityInfo();
        var hr = null as Number?;
        var power = null as Number?;
        var cadence = null as Number?;
        if (info != null) {
            hr = info.currentHeartRate;
            power = info.currentPower;
            cadence = info.currentCadence;
        }
        var zone = HrZones.zoneFor(hr, _zones);
        var clock = System.getClockTime();

        ScreenRows.clear(dc);
        ScreenRows.drawText(dc, rows[0], slots[0],
            DisplayUnits.timeOfDayText(clock.hour, clock.min, System.getDeviceSettings().is24Hour),
            Graphics.COLOR_WHITE);
        ScreenRows.drawText(dc, rows[1], slots[1], DisplayUnits.readingText(hr), Graphics.COLOR_RED);
        ScreenRows.drawText(dc, rows[2], slots[2], zone == null ? "bpm" : "bpm  Z" + zone, zoneColor(zone));
        ScreenRows.drawDivider(dc, slots[3], rows[5], slots[5]);
        ScreenRows.drawFields(dc, rows[4], slots[4], rows[5], slots[5],
            [DisplayUnits.readingText(power), DisplayUnits.readingText(cadence)] as Array<String>,
            ["W", "rpm"] as Array<String>);
    }

    // Garmin's usual zone colours.
    private function zoneColor(zone as Number?) as Graphics.ColorType {
        if (zone == null || zone <= 1) {
            return Graphics.COLOR_LT_GRAY;
        } else if (zone == 2) {
            return Graphics.COLOR_BLUE;
        } else if (zone == 3) {
            return Graphics.COLOR_GREEN;
        } else if (zone == 4) {
            return Graphics.COLOR_ORANGE;
        }
        return Graphics.COLOR_RED;
    }
}
