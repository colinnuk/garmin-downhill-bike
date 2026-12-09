import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// The plain readings data fields are formatted from. Run and session totals are
// never missing; sensor and GPS readings are null without a reading.
class FieldInputs {
    public var distanceUnits as System.UnitsSystem = System.UNIT_METRIC;
    public var elevationUnits as System.UnitsSystem = System.UNIT_METRIC;
    public var is24Hour as Boolean = true;

    public var speedMps as Float? = null;
    // The run in progress, or the run just finished while on uplift.
    public var runDurationMs as Number = 0;
    public var runDropM as Float = 0.0;
    public var runMaxSpeedMps as Float = 0.0;
    public var runDistanceM as Float = 0.0;
    public var runNumber as Number = 0;

    public var runCount as Number = 0;
    public var totalDescentM as Float = 0.0;
    public var sessionMaxSpeedMps as Float = 0.0;
    public var rideTimeMs as Number = 0;

    public var heartRate as Number? = null;
    public var hrZone as Number? = null;
    public var power as Number? = null;
    public var cadence as Number? = null;

    public var clockHour as Number = 0;
    public var clockMinute as Number = 0;
    public var altitudeM as Float? = null;
    public var distanceM as Float? = null;

    function initialize() {
    }
}

// Every field a data screen can show: its menu name, the widest value and label
// it can draw (for ScreenRows sizing), and how it formats. Formatting is pure over
// FieldInputs so it can be unit-tested; read() gathers them on the watch.
module DataFields {

    // Ids are persisted with the rider's screen setup: never renumber or reuse
    // one. Add new fields at the end.
    enum Field {
        SPEED = 0,
        RUN_TIME = 1,
        RUN_DROP = 2,
        RUN_MAX_SPEED = 3,
        RUN_DISTANCE = 4,
        RUN_NUMBER = 5,
        RUNS = 6,
        TOTAL_DESCENT = 7,
        SESSION_MAX_SPEED = 8,
        RIDE_TIME = 9,
        HEART_RATE = 10,
        HR_ZONE = 11,
        POWER = 12,
        CADENCE = 13,
        CLOCK = 14,
        ALTITUDE = 15,
        DISTANCE = 16
    }

    // Menu order.
    const ALL = [
        SPEED, RUN_TIME, RUN_DROP, RUN_MAX_SPEED, RUN_DISTANCE, RUN_NUMBER,
        RUNS, TOTAL_DESCENT, SESSION_MAX_SPEED, RIDE_TIME,
        HEART_RATE, HR_ZONE, POWER, CADENCE, CLOCK, ALTITUDE, DISTANCE
    ] as Array<Field>;

    // Widest values, indexed by id. Those the current screens show match them.
    const SAMPLES = [
        "88.8", "8:88:88", "8888", "888.8", "88.88", "888",
        "888", "88888", "888.8", "88:88:88",
        "888", "8", "8888", "888", "12:88", "88888", "888.88"
    ] as Array<String>;

    // Widest labels (statute where that's wider), indexed by id.
    const LABEL_SAMPLES = [
        "km/h", "run time", "drop ft", "max km/h", "run km", "run",
        "runs", "descent ft", "max km/h", "ride time",
        "bpm  Z5", "HR zone", "W", "rpm", "time", "alt ft", "dist km"
    ] as Array<String>;

    function isField(id as Number) as Boolean {
        return id >= 0 && id < ALL.size();
    }

    function sample(field as Field) as String {
        return SAMPLES[field];
    }

    function labelSample(field as Field) as String {
        return LABEL_SAMPLES[field];
    }

    function menuName(field as Field) as ResourceId {
        return [
            Rez.Strings.FieldSpeed, Rez.Strings.FieldRunTime, Rez.Strings.FieldRunDrop,
            Rez.Strings.FieldRunMaxSpeed, Rez.Strings.FieldRunDistance, Rez.Strings.FieldRunNumber,
            Rez.Strings.FieldRuns, Rez.Strings.FieldTotalDescent, Rez.Strings.FieldSessionMaxSpeed,
            Rez.Strings.FieldRideTime, Rez.Strings.FieldHeartRate, Rez.Strings.FieldHrZone,
            Rez.Strings.FieldPower, Rez.Strings.FieldCadence, Rez.Strings.FieldClock,
            Rez.Strings.FieldAltitude, Rez.Strings.FieldDistance
        ][field] as ResourceId;
    }

    // [valueText, labelText, valueColour, labelColour]. In a hero slot the label is
    // the unit line under the value; in a pair slot it's the label row.
    function format(field as Field, inputs as FieldInputs) as Array<String or Graphics.ColorType> {
        var dist = inputs.distanceUnits;
        var elev = inputs.elevationUnits;
        var value = "--";
        var label = "";
        var valueColor = Graphics.COLOR_WHITE;
        var labelColor = Graphics.COLOR_LT_GRAY;
        switch (field) {
            case SPEED:
                value = DisplayUnits.speedText(inputs.speedMps, dist);
                label = DisplayUnits.speedLabel(dist);
                break;
            case RUN_TIME:
                value = DisplayUnits.durationText(inputs.runDurationMs);
                label = "run time";
                break;
            case RUN_DROP:
                value = DisplayUnits.elevationText(inputs.runDropM, elev);
                label = "drop " + DisplayUnits.elevationLabel(elev);
                break;
            case RUN_MAX_SPEED:
                value = DisplayUnits.speedText(inputs.runMaxSpeedMps, dist);
                label = "max " + DisplayUnits.speedLabel(dist);
                break;
            case RUN_DISTANCE:
                value = DisplayUnits.distanceText(inputs.runDistanceM, dist);
                label = "run " + DisplayUnits.distanceLabel(dist);
                break;
            case RUN_NUMBER:
                value = inputs.runNumber.toString();
                label = "run";
                break;
            case RUNS:
                value = inputs.runCount.toString();
                label = "runs";
                break;
            case TOTAL_DESCENT:
                value = DisplayUnits.elevationText(inputs.totalDescentM, elev);
                label = "descent " + DisplayUnits.elevationLabel(elev);
                break;
            case SESSION_MAX_SPEED:
                value = DisplayUnits.speedText(inputs.sessionMaxSpeedMps, dist);
                label = "max " + DisplayUnits.speedLabel(dist);
                break;
            case RIDE_TIME:
                value = DisplayUnits.durationText(inputs.rideTimeMs);
                label = "ride time";
                break;
            case HEART_RATE:
                value = DisplayUnits.readingText(inputs.heartRate);
                label = inputs.hrZone == null ? "bpm" : "bpm  Z" + inputs.hrZone;
                valueColor = Graphics.COLOR_RED;
                labelColor = zoneColor(inputs.hrZone);
                break;
            case HR_ZONE:
                value = DisplayUnits.readingText(inputs.hrZone);
                label = "HR zone";
                valueColor = zoneColor(inputs.hrZone);
                break;
            case POWER:
                value = DisplayUnits.readingText(inputs.power);
                label = "W";
                break;
            case CADENCE:
                value = DisplayUnits.readingText(inputs.cadence);
                label = "rpm";
                break;
            case CLOCK:
                value = DisplayUnits.timeOfDayText(inputs.clockHour, inputs.clockMinute, inputs.is24Hour);
                label = "time";
                break;
            case ALTITUDE:
                var altitude = inputs.altitudeM;
                value = altitude == null ? "--" : DisplayUnits.elevationText(altitude, elev);
                label = "alt " + DisplayUnits.elevationLabel(elev);
                break;
            case DISTANCE:
                var distance = inputs.distanceM;
                value = distance == null ? "--" : DisplayUnits.distanceText(distance, dist);
                label = "dist " + DisplayUnits.distanceLabel(dist);
                break;
        }
        return [value, label, valueColor, labelColor] as Array<String or Graphics.ColorType>;
    }

    // Garmin's usual HR zone colours; grey below zone 2 or when unknown.
    function zoneColor(zone as Number?) as Graphics.ColorType {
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

    // Gathers the readings on the watch. zones is UserProfile.getHeartRateZones().
    function read(controller as RecordingController, zones as Array<Number>?) as FieldInputs {
        var inputs = new FieldInputs();
        var settings = System.getDeviceSettings();
        inputs.distanceUnits = settings.distanceUnits;
        inputs.elevationUnits = settings.elevationUnits;
        inputs.is24Hour = settings.is24Hour;

        var run = controller.getRunStats();
        inputs.runDurationMs = run.durationMs;
        inputs.runDropM = run.verticalDropM;
        inputs.runMaxSpeedMps = run.maxSpeedMps;
        inputs.runDistanceM = run.distanceM;
        inputs.runNumber = run.number;

        var session = controller.getSessionStats();
        inputs.runCount = session.runCount;
        inputs.totalDescentM = session.totalDescentM;
        inputs.sessionMaxSpeedMps = session.maxSpeedMps;
        inputs.rideTimeMs = session.rideTimeMs;

        var info = Activity.getActivityInfo();
        if (info != null) {
            inputs.speedMps = info.currentSpeed;
            inputs.heartRate = info.currentHeartRate;
            inputs.power = info.currentPower;
            inputs.cadence = info.currentCadence;
            inputs.altitudeM = info.altitude;
            inputs.distanceM = info.elapsedDistance;
        }
        inputs.hrZone = HrZones.zoneFor(inputs.heartRate, zones);

        var clock = System.getClockTime();
        inputs.clockHour = clock.hour;
        inputs.clockMinute = clock.min;
        return inputs;
    }
}
