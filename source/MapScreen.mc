import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.System;
import Toybox.WatchUi;

// Map data screen: the native track map in preview mode, which keeps itself
// centred on the rider and draws the session's track. It is view-only, so
// input goes to the recording delegate like any other data screen. Built
// from a plain MapTrackView (not a subclass) so the app still compiles for
// watches without one.
module MapScreen {

    // Half the height of the area shown at first, in degrees of latitude (~450 m).
    const HALF_SPAN_DEG = 0.004;

    function isAvailable() as Boolean {
        return WatchUi has :MapTrackView;
    }

    // Only call when isAvailable().
    function create() as WatchUi.View {
        var map = new WatchUi.MapTrackView();
        map.setMapMode(WatchUi.MAP_MODE_PREVIEW);
        var settings = System.getDeviceSettings();
        map.setScreenVisibleArea(0, 0, settings.screenWidth, settings.screenHeight);
        var info = Position.getInfo();
        if (info.position != null) {
            var centre = (info.position as Position.Location).toDegrees();
            var lat = centre[0].toFloat();
            var lon = centre[1].toFloat();
            // Widen longitude so the area is roughly square on the ground.
            var halfLon = HALF_SPAN_DEG / Math.cos(Math.toRadians(lat)).abs();
            map.setMapVisibleArea(
                new Position.Location({:latitude => lat + HALF_SPAN_DEG, :longitude => lon - halfLon, :format => :degrees}),
                new Position.Location({:latitude => lat - HALF_SPAN_DEG, :longitude => lon + halfLon, :format => :degrees}));
        }
        return map;
    }
}
