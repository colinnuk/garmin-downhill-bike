import Toybox.Application;
import Toybox.Lang;

// Turns the rider's app settings into the detector's config. Values outside the
// ranges below are clamped; missing or non-numeric values fall back to the defaults.
// The ranges match the min/max in resources/settings/settings.xml.
module DetectorSettings {

    const CLIMB_RATE_MIN = 300;     // m/h
    const CLIMB_RATE_MAX = 6000;
    const UPLIFT_SPEED_MIN = 5;     // km/h
    const UPLIFT_SPEED_MAX = 60;
    const HOLD_TIME_MIN = 5;        // s
    const HOLD_TIME_MAX = 120;
    const RESUME_SPEED_MIN = 2;     // km/h
    const RESUME_SPEED_MAX = 30;

    // Reads the current settings.
    function load() as DetectorConfig {
        return toConfig(
            Properties.getValue("upliftClimbRate"),
            Properties.getValue("upliftSpeed"),
            Properties.getValue("upliftHoldTime"),
            Properties.getValue("resumeSpeed")
        );
    }

    function toConfig(climbRate as Object?, upliftSpeed as Object?, holdTime as Object?, resumeSpeed as Object?) as DetectorConfig {
        var config = new DetectorConfig();
        config.climbRateMetresPerHour = clamp(climbRate, config.climbRateMetresPerHour, CLIMB_RATE_MIN, CLIMB_RATE_MAX);
        config.upliftSpeedKmh = clamp(upliftSpeed, config.upliftSpeedKmh, UPLIFT_SPEED_MIN, UPLIFT_SPEED_MAX);
        config.holdTimeS = clamp(holdTime, config.holdTimeS, HOLD_TIME_MIN, HOLD_TIME_MAX);
        config.resumeSpeedKmh = clamp(resumeSpeed, config.resumeSpeedKmh, RESUME_SPEED_MIN, RESUME_SPEED_MAX);
        return config;
    }

    function clamp(value as Object?, fallback as Float, min as Number, max as Number) as Float {
        if (!(value instanceof Number || value instanceof Float || value instanceof Long || value instanceof Double)) {
            return fallback;
        }
        var result = (value as Numeric).toFloat();
        if (result < min) {
            return min.toFloat();
        }
        if (result > max) {
            return max.toFloat();
        }
        return result;
    }
}
