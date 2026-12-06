import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// Session data screen: run count, total descent, max speed and ride time so far.
class SessionView extends WatchUi.View {

    private var _controller as RecordingController;
    private var _refresh as Timer.Timer;
    private var _screen as SessionScreen;

    function initialize(controller as RecordingController) {
        View.initialize();
        _controller = controller;
        _refresh = new Timer.Timer();
        _screen = new SessionScreen(WatchUi.loadResource(Rez.Strings.SessionTitle) as String);
    }

    function onLayout(dc as Dc) as Void {
        _screen.layout(dc);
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
        _screen.draw(dc, _controller.getSessionStats());
    }
}
