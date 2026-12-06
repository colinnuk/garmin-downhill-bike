import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.WatchUi;

class GpsWaitView extends WatchUi.View {

    private var _quality as Position.Quality = Position.QUALITY_NOT_AVAILABLE;
    private var _appName as String;
    private var _acquiring as String;
    private var _ready as String;
    private var _pressStart as String;
    private var _rows as Array<ScreenRows.Row>;
    private var _slots as Array<ScreenLayout.Slot>?;

    function initialize() {
        View.initialize();
        _appName = WatchUi.loadResource(Rez.Strings.AppName) as String;
        _acquiring = WatchUi.loadResource(Rez.Strings.GpsAcquiring) as String;
        _ready = WatchUi.loadResource(Rez.Strings.GpsReady) as String;
        _pressStart = WatchUi.loadResource(Rez.Strings.PressStart) as String;
        _rows = [
            ScreenRows.text(ScreenRows.TITLE_FONTS, [_appName]),
            ScreenRows.text([Graphics.FONT_MEDIUM, Graphics.FONT_SMALL, Graphics.FONT_TINY] as Array<Graphics.FontDefinition>,
                [_acquiring, _ready]),
            ScreenRows.text(ScreenRows.TITLE_FONTS, [_pressStart])
        ] as Array<ScreenRows.Row>;
    }

    function setQuality(quality as Position.Quality) as Void {
        _quality = quality;
        WatchUi.requestUpdate();
    }

    function onLayout(dc as Dc) as Void {
        _slots = ScreenRows.fit(dc, _rows);
    }

    // App name, GPS status, then the START prompt once GPS is ready.
    function onUpdate(dc as Dc) as Void {
        if (_slots == null) {
            onLayout(dc);
        }
        var slots = _slots as Array<ScreenLayout.Slot>;
        var rows = _rows;
        var ready = GpsStatus.isReady(_quality);

        ScreenRows.clear(dc);
        ScreenRows.drawText(dc, rows[0], slots[0], _appName, Graphics.COLOR_WHITE);
        if (ready) {
            ScreenRows.drawText(dc, rows[1], slots[1], _ready, Graphics.COLOR_GREEN);
            ScreenRows.drawText(dc, rows[2], slots[2], _pressStart, Graphics.COLOR_WHITE);
        } else {
            ScreenRows.drawText(dc, rows[1], slots[1], _acquiring, Graphics.COLOR_YELLOW);
        }
    }
}
