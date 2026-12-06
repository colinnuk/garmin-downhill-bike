import Toybox.Lang;
import Toybox.Position;
import Toybox.Test;

(:test)
function gpsIsNotReadyWithoutAFix(logger as Logger) as Boolean {
    Test.assertEqual(GpsStatus.isReady(Position.QUALITY_NOT_AVAILABLE), false);
    Test.assertEqual(GpsStatus.isReady(Position.QUALITY_LAST_KNOWN), false);
    Test.assertEqual(GpsStatus.isReady(Position.QUALITY_POOR), false);
    return true;
}

(:test)
function gpsIsReadyOnceQualityIsUsable(logger as Logger) as Boolean {
    Test.assertEqual(GpsStatus.isReady(Position.QUALITY_USABLE), true);
    Test.assertEqual(GpsStatus.isReady(Position.QUALITY_GOOD), true);
    return true;
}
