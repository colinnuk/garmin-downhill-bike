import Toybox.Lang;
import Toybox.Math;

// The maths behind the on-watch threshold pickers: each setting's property key,
// range (from DetectorSettings, the single source of truth), step, unit and
// default, the picker's value list, and where the picker opens. No WatchUi, so
// it can be unit-tested.
module SettingsValues {

    enum Setting {
        CLIMB_RATE,
        UPLIFT_SPEED,
        HOLD_TIME,
        RESUME_SPEED
    }

    const SETTINGS = [CLIMB_RATE, UPLIFT_SPEED, HOLD_TIME, RESUME_SPEED] as Array<Setting>;

    const KEYS = ["upliftClimbRate", "upliftSpeed", "upliftHoldTime", "resumeSpeed"] as Array<String>;
    const MINS = [
        DetectorSettings.CLIMB_RATE_MIN, DetectorSettings.UPLIFT_SPEED_MIN,
        DetectorSettings.HOLD_TIME_MIN, DetectorSettings.RESUME_SPEED_MIN
    ] as Array<Number>;
    const MAXES = [
        DetectorSettings.CLIMB_RATE_MAX, DetectorSettings.UPLIFT_SPEED_MAX,
        DetectorSettings.HOLD_TIME_MAX, DetectorSettings.RESUME_SPEED_MAX
    ] as Array<Number>;
    const STEPS = [100, 1, 5, 1] as Array<Number>;
    // As in resources/settings/properties.xml.
    const DEFAULTS = [1500, 15, 15, 6] as Array<Number>;

    // Picker values and sublabels stay metric, like the phone settings.
    const UNITS = ["m/h", "km/h", "s", "km/h"] as Array<String>;

    // The Application.Properties key, shared with the phone settings.
    function key(setting as Setting) as String {
        return KEYS[setting];
    }

    function unit(setting as Setting) as String {
        return UNITS[setting];
    }

    function minimum(setting as Setting) as Number {
        return MINS[setting];
    }

    function maximum(setting as Setting) as Number {
        return MAXES[setting];
    }

    function step(setting as Setting) as Number {
        return STEPS[setting];
    }

    // How many values the picker offers, min to max inclusive.
    function count(setting as Setting) as Number {
        return (maximum(setting) - minimum(setting)) / step(setting) + 1;
    }

    function valueAt(setting as Setting, index as Number) as Number {
        return minimum(setting) + index * step(setting);
    }

    function defaultValue(setting as Setting) as Number {
        return DEFAULTS[setting];
    }

    // Where the picker opens for a stored value: the nearest step (ties go up),
    // the nearest end if it's out of range, or the default if it isn't a number.
    function startIndex(setting as Setting, stored as Object?) as Number {
        var min = minimum(setting);
        var value = DetectorSettings.clamp(stored, defaultValue(setting).toFloat(), min, maximum(setting));
        return Math.floor((value - min) / step(setting) + 0.5).toNumber();
    }

    // "1500 m/h": the value the detector uses for a stored value (clamped, or the
    // default if missing), not snapped to a step.
    function valueText(setting as Setting, stored as Object?) as String {
        var value = DetectorSettings.clamp(stored, defaultValue(setting).toFloat(), minimum(setting), maximum(setting));
        var whole = value.toNumber();
        var text = whole == value ? whole.toString() : value.format("%.1f");
        return text + " " + unit(setting);
    }
}
