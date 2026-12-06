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

    function initialize() {
        View.initialize();
        _refresh = new Timer.Timer();
    }

    function onShow() as Void {
        _zones = UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_BIKING);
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
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 15 / 100, Graphics.FONT_SMALL,
            DisplayUnits.timeOfDayText(clock.hour, clock.min, System.getDeviceSettings().is24Hour), center);

        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 37 / 100, Graphics.FONT_NUMBER_MEDIUM, DisplayUnits.readingText(hr), center);
        dc.setColor(zoneColor(zone), Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h * 53 / 100, Graphics.FONT_TINY,
            zone == null ? "bpm" : "bpm  Z" + zone, center);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w * 15 / 100, h * 62 / 100, w * 85 / 100, h * 62 / 100);
        dc.drawLine(cx, h * 62 / 100, cx, h * 90 / 100);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 32 / 100, h * 72 / 100, Graphics.FONT_NUMBER_MILD, DisplayUnits.readingText(power), center);
        dc.drawText(w * 68 / 100, h * 72 / 100, Graphics.FONT_NUMBER_MILD, DisplayUnits.readingText(cadence), center);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w * 32 / 100, h * 83 / 100, Graphics.FONT_XTINY, "W", center);
        dc.drawText(w * 68 / 100, h * 83 / 100, Graphics.FONT_XTINY, "rpm", center);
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
