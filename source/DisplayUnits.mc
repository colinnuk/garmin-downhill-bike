import Toybox.Lang;
import Toybox.System;

// Formats readings for the data screens in the watch's own units.
module DisplayUnits {

    const KMH_PER_MPS = 3.6;
    const MPH_PER_MPS = 2.236936;
    const FEET_PER_METRE = 3.28084;
    const METRES_PER_KM = 1000.0;
    const METRES_PER_MILE = 1609.344;

    function speedText(speedMps as Float?, units as System.UnitsSystem) as String {
        if (speedMps == null) {
            return "--";
        }
        var factor = units == System.UNIT_STATUTE ? MPH_PER_MPS : KMH_PER_MPS;
        return (speedMps * factor).format("%.1f");
    }

    function speedLabel(units as System.UnitsSystem) as String {
        return units == System.UNIT_STATUTE ? "mph" : "km/h";
    }

    // Whole metres or feet, following the watch's elevation units.
    function elevationText(metres as Float, units as System.UnitsSystem) as String {
        var factor = units == System.UNIT_STATUTE ? FEET_PER_METRE : 1.0;
        return (metres * factor).format("%.0f");
    }

    function elevationLabel(units as System.UnitsSystem) as String {
        return units == System.UNIT_STATUTE ? "ft" : "m";
    }

    // Two decimals of kilometres or miles, following the watch's distance units.
    function distanceText(metres as Float, units as System.UnitsSystem) as String {
        var metresPerUnit = units == System.UNIT_STATUTE ? METRES_PER_MILE : METRES_PER_KM;
        return (metres / metresPerUnit).format("%.2f");
    }

    function distanceLabel(units as System.UnitsSystem) as String {
        return units == System.UNIT_STATUTE ? "mi" : "km";
    }

    // HR, power, cadence: "--" when the sensor isn't giving a reading.
    function readingText(value as Number?) as String {
        return value == null ? "--" : value.toString();
    }

    function timeOfDayText(hour as Number, minute as Number, is24Hour as Boolean) as String {
        if (!is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        return Lang.format("$1$:$2$", [hour, minute.format("%02d")]);
    }

    // m:ss under an hour, h:mm:ss from then on.
    function durationText(ms as Number) as String {
        var totalSeconds = ms / 1000;
        var hours = totalSeconds / 3600;
        var minutes = (totalSeconds % 3600) / 60;
        var seconds = totalSeconds % 60;
        if (hours > 0) {
            return Lang.format("$1$:$2$:$3$", [hours, minutes.format("%02d"), seconds.format("%02d")]);
        }
        return Lang.format("$1$:$2$", [minutes, seconds.format("%02d")]);
    }
}
