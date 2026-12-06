import Toybox.Lang;
import Toybox.Test;

// UserProfile zones: [zone 1 floor, zone 1 top, zone 2 top, zone 3 top, zone 4 top, zone 5 top].
const TEST_ZONES = [95, 114, 133, 152, 171, 190] as Array<Number>;

(:test)
function hrZoneFollowsTheUserProfileBoundaries(logger as Logger) as Boolean {
    Test.assertEqual(HrZones.zoneFor(100, TEST_ZONES) as Number, 1);
    Test.assertEqual(HrZones.zoneFor(114, TEST_ZONES) as Number, 1);
    Test.assertEqual(HrZones.zoneFor(115, TEST_ZONES) as Number, 2);
    Test.assertEqual(HrZones.zoneFor(140, TEST_ZONES) as Number, 3);
    Test.assertEqual(HrZones.zoneFor(171, TEST_ZONES) as Number, 4);
    Test.assertEqual(HrZones.zoneFor(180, TEST_ZONES) as Number, 5);
    return true;
}

(:test)
function hrZoneIsZeroBelowZoneOneAndFiveAboveTheTop(logger as Logger) as Boolean {
    Test.assertEqual(HrZones.zoneFor(60, TEST_ZONES) as Number, 0);
    Test.assertEqual(HrZones.zoneFor(205, TEST_ZONES) as Number, 5);
    return true;
}

(:test)
function hrZoneIsUnknownWithoutHrOrZones(logger as Logger) as Boolean {
    Test.assert(HrZones.zoneFor(null, TEST_ZONES) == null);
    Test.assert(HrZones.zoneFor(140, null) == null);
    Test.assert(HrZones.zoneFor(140, [] as Array<Number>) == null);
    return true;
}

(:test)
function maxHrIsTheTopOfZoneFive(logger as Logger) as Boolean {
    Test.assertEqual(HrZones.maxHr(TEST_ZONES, null) as Number, 190);
    return true;
}

(:test)
function maxHrFallsBackToTheDefaultZones(logger as Logger) as Boolean {
    var defaultZones = [90, 110, 128, 146, 164, 182] as Array<Number>;
    Test.assertEqual(HrZones.maxHr(TEST_ZONES, defaultZones) as Number, 190);
    Test.assertEqual(HrZones.maxHr(null, defaultZones) as Number, 182);
    Test.assertEqual(HrZones.maxHr([] as Array<Number>, defaultZones) as Number, 182);
    Test.assertEqual(HrZones.maxHr([0, 0, 0, 0, 0, 0] as Array<Number>, defaultZones) as Number, 182);
    return true;
}

(:test)
function maxHrIsUnknownWithoutZones(logger as Logger) as Boolean {
    Test.assert(HrZones.maxHr(null, null) == null);
    Test.assert(HrZones.maxHr([] as Array<Number>, [0, 0, 0, 0, 0, 0] as Array<Number>) == null);
    return true;
}
