import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Lang;
import Toybox.WatchUi;

// Records a Cycling / Downhill activity through ActivityRecording. GPS track,
// speed, distance, altitude, HR, cadence and power are recorded by the session
// itself while location events and those sensors are enabled.
class GarminActivitySession extends ActivitySession {

    private var _session as ActivityRecording.Session?;

    function initialize() {
        ActivitySession.initialize();
    }

    function start() as Void {
        var session = _session;
        if (session == null) {
            session = ActivityRecording.createSession({
                :name => WatchUi.loadResource(Rez.Strings.AppName) as String,
                :sport => Activity.SPORT_CYCLING,
                :subSport => Activity.SUB_SPORT_DOWNHILL
            });
            _session = session;
        }
        session.start();
    }

    function stop() as Void {
        var session = _session;
        if (session != null) {
            session.stop();
        }
    }

    function addLap() as Void {
        var session = _session;
        if (session != null) {
            session.addLap();
        }
    }

    function save() as Void {
        var session = _session;
        if (session != null) {
            session.save();
            _session = null;
        }
    }

    function discard() as Void {
        var session = _session;
        if (session != null) {
            session.discard();
            _session = null;
        }
    }

    function isRecording() as Boolean {
        var session = _session;
        return session != null && session.isRecording();
    }
}
