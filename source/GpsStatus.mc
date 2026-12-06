import Toybox.Lang;
import Toybox.Position;

module GpsStatus {

    // A fix is good enough to record once the device reports usable quality.
    function isReady(quality as Position.Quality) as Boolean {
        return quality >= Position.QUALITY_USABLE;
    }
}
