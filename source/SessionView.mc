import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Session data screen: run count, total descent, max speed and ride time so far.
class SessionView extends WatchUi.View {

    private var _controller as RecordingController;
    private var _refresh as Timer.Timer;
    private var _title as String;

    function initialize(controller as RecordingController) {
        View.initialize();
        _controller = controller;
        _refresh = new Timer.Timer();
        _title = WatchUi.loadResource(Rez.Strings.SessionTitle) as String;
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
        StatsGrid.drawSession(dc, _title, _controller.getSessionStats());
    }
}
