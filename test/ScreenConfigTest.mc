import Toybox.Lang;
import Toybox.Test;

(:test)
module ScreenConfigFixture {

    function types(list as Array<ScreenConfig.Screen>) as Array<Number> {
        var result = [] as Array<Number>;
        for (var i = 0; i < list.size(); i++) {
            result.add(ScreenConfig.typeOf(list[i]));
        }
        return result;
    }

    function addOptions(list as Array<ScreenConfig.Screen>, mapAvailable as Boolean) as Array<Number> {
        var options = ScreenConfig.addOptions(list, mapAvailable);
        var result = [] as Array<Number>;
        for (var i = 0; i < options.size(); i++) {
            result.add(options[i]);
        }
        return result;
    }

    // Data screen names joined with "|", for one-line assertions.
    function names(list as Array<ScreenConfig.Screen>) as String {
        var result = "";
        for (var i = 0; i < list.size(); i++) {
            if (ScreenConfig.typeOf(list[i]) == ScreenConfig.DATA) {
                result += (result.equals("") ? "" : "|") + ScreenConfig.nameOf(list[i]);
            }
        }
        return result;
    }

    function sameArray(a as Array<Number>, b as Array<Number>) as Boolean {
        if (a.size() != b.size()) {
            return false;
        }
        for (var i = 0; i < a.size(); i++) {
            if (a[i] != b[i]) {
                return false;
            }
        }
        return true;
    }

    function assertArray(actual as Array<Number>, expected as Array<Number>) as Void {
        Test.assertMessage(sameArray(actual, expected), "expected " + expected.toString() + " got " + actual.toString());
    }

    function assertScreen(screen as ScreenConfig.Screen, name as String, header as Number, layout as Number, fields as Array<Number>) as Void {
        Test.assertEqual(ScreenConfig.typeOf(screen), ScreenConfig.DATA);
        Test.assertEqual(ScreenConfig.nameOf(screen), name);
        Test.assertEqual(ScreenConfig.headerOf(screen), header);
        Test.assertEqual(ScreenConfig.layoutOf(screen), layout);
        assertArray(ScreenConfig.fieldsOf(screen), fields);
    }
}

(:test)
function defaultsReproduceTodaysFiveScreens(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(list),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.RUNS, ScreenConfig.MAP]);
    ScreenConfigFixture.assertScreen(list[0], "Current Run", ScreenConfig.HEADER_STATE, 3,
        [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    ScreenConfigFixture.assertScreen(list[1], "Session", ScreenConfig.HEADER_TITLE, 4,
        [DataFields.RUNS, DataFields.TOTAL_DESCENT, DataFields.SESSION_MAX_SPEED, DataFields.RIDE_TIME]);
    ScreenConfigFixture.assertScreen(list[2], "HR & Sensors", ScreenConfig.HEADER_CLOCK, 3,
        [DataFields.HEART_RATE, DataFields.POWER, DataFields.CADENCE]);
    return true;
}

(:test)
function nextAndPreviousWrapForAnyListLength(logger as Logger) as Boolean {
    Test.assertEqual(ScreenConfig.next(0, 1), 0);
    Test.assertEqual(ScreenConfig.previous(0, 1), 0);
    for (var size = 2; size <= ScreenConfig.MAX_SCREENS; size++) {
        Test.assertEqual(ScreenConfig.next(0, size), 1);
        Test.assertEqual(ScreenConfig.next(size - 1, size), 0);
        Test.assertEqual(ScreenConfig.previous(0, size), size - 1);
        Test.assertEqual(ScreenConfig.previous(size - 1, size), size - 2);
    }
    return true;
}

(:test)
function clampKeepsTheIndexInsideAShorterList(logger as Logger) as Boolean {
    Test.assertEqual(ScreenConfig.clamp(2, 5), 2);
    Test.assertEqual(ScreenConfig.clamp(4, 4), 3);
    Test.assertEqual(ScreenConfig.clamp(7, 1), 0);
    Test.assertEqual(ScreenConfig.clamp(-1, 3), 0);
    return true;
}

(:test)
function aSavedListLoadsBackUnchanged(logger as Logger) as Boolean {
    var list = [
        ScreenConfig.screenOf(ScreenConfig.MAP),
        ScreenConfig.dataScreen("Screen 2", ScreenConfig.HEADER_NONE, 1, [DataFields.RUN_MAX_SPEED] as Array<Number>),
        ScreenConfig.screenOf(ScreenConfig.RUNS),
        ScreenConfig.dataScreen("Session", ScreenConfig.HEADER_TITLE, 2, [DataFields.ALTITUDE, DataFields.ALTITUDE] as Array<Number>)
    ] as Array<ScreenConfig.Screen>;
    var stored = ScreenConfig.toStorage(list);
    Test.assertEqual(stored["version"] as Number, 1);

    var loaded = ScreenConfig.load(stored, true);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(loaded),
        [ScreenConfig.MAP, ScreenConfig.DATA, ScreenConfig.RUNS, ScreenConfig.DATA]);
    ScreenConfigFixture.assertScreen(loaded[1], "Screen 2", ScreenConfig.HEADER_NONE, 1, [DataFields.RUN_MAX_SPEED]);
    ScreenConfigFixture.assertScreen(loaded[3], "Session", ScreenConfig.HEADER_TITLE, 2, [DataFields.ALTITUDE, DataFields.ALTITUDE]);
    return true;
}

(:test)
function unreadableStorageLoadsTheDefaults(logger as Logger) as Boolean {
    var bad = [
        null,
        "screens",
        42,
        [1, 2, 3],
        {},
        {"version" => 2, "screens" => [{"type" => 1}]},
        {"version" => "1", "screens" => [{"type" => 1}]},
        {"version" => 1},
        {"version" => 1, "screens" => "lots"},
        {"version" => 1, "screens" => []},
        {"version" => 1, "screens" => [null, 7, "x", {"type" => 9}, {"type" => "DATA"}, {}]}
    ] as Array<Object?>;
    for (var i = 0; i < bad.size(); i++) {
        var loaded = ScreenConfig.load(bad[i], true);
        Test.assertEqualMessage(loaded.size(), 5, "case " + i);
        Test.assertEqualMessage(ScreenConfigFixture.names(loaded), "Current Run|Session|HR & Sensors", "case " + i);
    }
    return true;
}

(:test)
function unknownFieldsFallBackToTheirSlotsLayoutDefault(logger as Logger) as Boolean {
    var raw = {"version" => 1, "screens" => [
        {"type" => 0, "name" => "Mine", "header" => 0, "layout" => 3, "fields" => [DataFields.POWER, 99, "speed"]}
    ]};
    var loaded = ScreenConfig.load(raw, true);
    ScreenConfigFixture.assertScreen(loaded[0], "Mine", ScreenConfig.HEADER_NONE, 3,
        [DataFields.POWER, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    return true;
}

(:test)
function wrongFieldCountsArePaddedOrTrimmed(logger as Logger) as Boolean {
    var raw = {"version" => 1, "screens" => [
        {"type" => 0, "name" => "Short", "header" => 2, "layout" => 4, "fields" => [DataFields.CLOCK]},
        {"type" => 0, "name" => "Long", "header" => 2, "layout" => 1, "fields" => [DataFields.CLOCK, DataFields.POWER]},
        {"type" => 0, "name" => "None", "header" => 2, "layout" => 2}
    ]};
    var loaded = ScreenConfig.load(raw, true);
    ScreenConfigFixture.assertScreen(loaded[0], "Short", ScreenConfig.HEADER_CLOCK, 4,
        [DataFields.CLOCK, DataFields.TOTAL_DESCENT, DataFields.SESSION_MAX_SPEED, DataFields.RIDE_TIME]);
    ScreenConfigFixture.assertScreen(loaded[1], "Long", ScreenConfig.HEADER_CLOCK, 1, [DataFields.CLOCK]);
    ScreenConfigFixture.assertScreen(loaded[2], "None", ScreenConfig.HEADER_CLOCK, 2, [DataFields.SPEED, DataFields.RUN_TIME]);
    return true;
}

(:test)
function unknownLayoutsHeadersAndNamesFallBack(logger as Logger) as Boolean {
    var raw = {"version" => 1, "screens" => [
        {"type" => 0, "name" => 5, "header" => 7, "layout" => 9, "fields" => [DataFields.POWER, DataFields.CADENCE, DataFields.CLOCK]},
        {"type" => 0, "header" => "x", "layout" => 0.5}
    ]};
    var loaded = ScreenConfig.load(raw, true);
    ScreenConfigFixture.assertScreen(loaded[0], "Screen 1", ScreenConfig.HEADER_CLOCK, 3,
        [DataFields.POWER, DataFields.CADENCE, DataFields.CLOCK]);
    ScreenConfigFixture.assertScreen(loaded[1], "Screen 2", ScreenConfig.HEADER_CLOCK, 3,
        [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    return true;
}

(:test)
function loadDropsBadEntriesDuplicatesAndUnavailableMap(logger as Logger) as Boolean {
    var raw = {"version" => 1, "screens" => [
        {"type" => 2},
        "junk",
        {"type" => 1},
        {"type" => 7},
        {"type" => 1.0},
        {"type" => 1},
        {"type" => 2},
        {"type" => 0, "name" => "A", "header" => 1, "layout" => 1, "fields" => [0]}
    ]};
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.load(raw, true)),
        [ScreenConfig.MAP, ScreenConfig.RUNS, ScreenConfig.DATA]);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.load(raw, false)),
        [ScreenConfig.RUNS, ScreenConfig.DATA]);
    return true;
}

(:test)
function onlyMapOnAWatchWithoutMapsLoadsTheDefaults(logger as Logger) as Boolean {
    var loaded = ScreenConfig.load({"version" => 1, "screens" => [{"type" => 2}]}, false);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(loaded),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.RUNS]);
    return true;
}

(:test)
function overLongListsKeepTheFirstEight(logger as Logger) as Boolean {
    var screens = [] as Array<Object>;
    for (var i = 1; i <= 10; i++) {
        screens.add({"type" => 0, "name" => "S" + i, "header" => 0, "layout" => 1, "fields" => [0]});
    }
    var loaded = ScreenConfig.load({"version" => 1, "screens" => screens}, true);
    Test.assertEqual(ScreenConfigFixture.names(loaded), "S1|S2|S3|S4|S5|S6|S7|S8");
    return true;
}

(:test)
function addingADataScreenAppendsTheLowestUnusedScreenN(logger as Logger) as Boolean {
    var list = [ScreenConfig.screenOf(ScreenConfig.RUNS)] as Array<ScreenConfig.Screen>;
    list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    Test.assertEqual(ScreenConfigFixture.names(list), "Screen 1|Screen 2|Screen 3");
    ScreenConfigFixture.assertScreen(list[3], "Screen 3", ScreenConfig.HEADER_CLOCK, 3,
        [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP]);

    list = ScreenConfig.remove(list, 2);
    list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    Test.assertEqual(ScreenConfigFixture.names(list), "Screen 1|Screen 3|Screen 2");
    return true;
}

(:test)
function addingLeavesTheGivenListAlone(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    ScreenConfig.add(list, ScreenConfig.DATA, true);
    Test.assertEqual(list.size(), 5);
    return true;
}

(:test)
function runsAndMapAreNeverAddedTwice(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    Test.assertEqual(ScreenConfig.add(list, ScreenConfig.RUNS, true).size(), 5);
    Test.assertEqual(ScreenConfig.add(list, ScreenConfig.MAP, true).size(), 5);

    list = ScreenConfig.remove(ScreenConfig.remove(list, 4), 3);
    list = ScreenConfig.add(ScreenConfig.add(list, ScreenConfig.MAP, true), ScreenConfig.RUNS, true);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(list),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.MAP, ScreenConfig.RUNS]);
    return true;
}

(:test)
function replacingAScreenPutsTheEditedOneInItsPlaceOnly(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    var edited = ScreenConfig.setLayout(list[1], 1);
    var result = ScreenConfig.replace(list, 1, edited);
    ScreenConfigFixture.assertScreen(result[1], "Session", ScreenConfig.HEADER_TITLE, 1, [DataFields.RUNS]);
    Test.assertEqual(ScreenConfigFixture.names(result), "Current Run|Session|HR & Sensors");
    Test.assertEqual(result.size(), 5);
    // The given list is left alone.
    Test.assertEqual(ScreenConfig.layoutOf(list[1]), 4);
    return true;
}

(:test)
function mapIsNeverAddedWhereUnavailable(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(false);
    Test.assertEqual(ScreenConfig.add(list, ScreenConfig.MAP, false).size(), 4);
    return true;
}

(:test)
function addingStopsAtEightScreens(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    for (var i = 0; i < 5; i++) {
        list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    }
    Test.assertEqual(list.size(), ScreenConfig.MAX_SCREENS);
    return true;
}

(:test)
function removingTakesOutOnlyThatScreen(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    var removed = ScreenConfig.remove(list, 1);
    Test.assertEqual(ScreenConfigFixture.names(removed), "Current Run|HR & Sensors");
    Test.assertEqual(removed.size(), 4);
    Test.assertEqual(list.size(), 5);
    return true;
}

(:test)
function theLastScreenCannotBeRemoved(logger as Logger) as Boolean {
    var list = [ScreenConfig.screenOf(ScreenConfig.RUNS)] as Array<ScreenConfig.Screen>;
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.remove(list, 0)), [ScreenConfig.RUNS]);
    return true;
}

(:test)
function movingSwapsWithTheNeighbour(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(false);
    Test.assertEqual(ScreenConfigFixture.names(ScreenConfig.move(list, 1, -1)), "Session|Current Run|HR & Sensors");
    Test.assertEqual(ScreenConfigFixture.names(ScreenConfig.move(list, 1, 1)), "Current Run|HR & Sensors|Session");
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.move(list, 2, 1)),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.RUNS, ScreenConfig.DATA]);
    Test.assertEqual(ScreenConfigFixture.names(list), "Current Run|Session|HR & Sensors");
    return true;
}

(:test)
function movingOffEitherEndDoesNothing(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(false);
    Test.assertEqual(ScreenConfigFixture.names(ScreenConfig.move(list, 0, -1)), "Current Run|Session|HR & Sensors");
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.move(list, 3, 1)),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.RUNS]);
    return true;
}

(:test)
function growingALayoutKeepsTheFieldsAndFillsFromItsDefaults(logger as Logger) as Boolean {
    var screen = ScreenConfig.dataScreen("Mine", ScreenConfig.HEADER_NONE, 1, [DataFields.POWER] as Array<Number>);
    ScreenConfigFixture.assertScreen(ScreenConfig.setLayout(screen, 3), "Mine", ScreenConfig.HEADER_NONE, 3,
        [DataFields.POWER, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    ScreenConfigFixture.assertScreen(ScreenConfig.setLayout(screen, 4), "Mine", ScreenConfig.HEADER_NONE, 4,
        [DataFields.POWER, DataFields.TOTAL_DESCENT, DataFields.SESSION_MAX_SPEED, DataFields.RIDE_TIME]);
    ScreenConfigFixture.assertScreen(screen, "Mine", ScreenConfig.HEADER_NONE, 1, [DataFields.POWER]);
    return true;
}

(:test)
function shrinkingALayoutKeepsTheFirstFields(logger as Logger) as Boolean {
    var session = ScreenConfig.defaults(false)[1];
    ScreenConfigFixture.assertScreen(ScreenConfig.setLayout(session, 2), "Session", ScreenConfig.HEADER_TITLE, 2,
        [DataFields.RUNS, DataFields.TOTAL_DESCENT]);
    ScreenConfigFixture.assertScreen(ScreenConfig.setLayout(session, 1), "Session", ScreenConfig.HEADER_TITLE, 1,
        [DataFields.RUNS]);
    return true;
}

(:test)
function settingTheHeaderChangesOnlyTheHeader(logger as Logger) as Boolean {
    var screen = ScreenConfig.defaults(false)[0];
    ScreenConfigFixture.assertScreen(ScreenConfig.setHeader(screen, ScreenConfig.HEADER_TITLE), "Current Run",
        ScreenConfig.HEADER_TITLE, 3, [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    Test.assertEqual(ScreenConfig.headerOf(screen), ScreenConfig.HEADER_STATE);
    return true;
}

(:test)
function settingAFieldChangesOnlyThatSlot(logger as Logger) as Boolean {
    var screen = ScreenConfig.defaults(false)[0];
    ScreenConfigFixture.assertScreen(ScreenConfig.setField(screen, 1, DataFields.SPEED), "Current Run",
        ScreenConfig.HEADER_STATE, 3, [DataFields.SPEED, DataFields.SPEED, DataFields.RUN_DROP]);
    ScreenConfigFixture.assertArray(ScreenConfig.fieldsOf(screen), [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP]);
    return true;
}

(:test)
function moveUpIsOfferedExceptOnTheFirstScreenAndMoveDownExceptOnTheLast(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    Test.assert(!ScreenConfig.canMoveUp(list, 0));
    Test.assert(ScreenConfig.canMoveDown(list, 0));
    Test.assert(ScreenConfig.canMoveUp(list, 4));
    Test.assert(!ScreenConfig.canMoveDown(list, 4));
    Test.assert(ScreenConfig.canMoveUp(list, 2) && ScreenConfig.canMoveDown(list, 2));
    var single = [ScreenConfig.screenOf(ScreenConfig.RUNS)] as Array<ScreenConfig.Screen>;
    Test.assert(!ScreenConfig.canMoveUp(single, 0) && !ScreenConfig.canMoveDown(single, 0));
    return true;
}

(:test)
function removeIsOfferedUnlessTheScreenIsAlone(logger as Logger) as Boolean {
    Test.assert(ScreenConfig.canRemove(ScreenConfig.defaults(false)));
    Test.assert(!ScreenConfig.canRemove([ScreenConfig.screenOf(ScreenConfig.MAP)] as Array<ScreenConfig.Screen>));
    return true;
}

(:test)
function addOffersOnlyScreensThatCanBeAdded(logger as Logger) as Boolean {
    var list = ScreenConfig.defaults(true);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.addOptions(list, true), [ScreenConfig.DATA]);

    list = ScreenConfig.remove(ScreenConfig.remove(list, 4), 3);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.addOptions(list, true),
        [ScreenConfig.DATA, ScreenConfig.RUNS, ScreenConfig.MAP]);
    ScreenConfigFixture.assertArray(ScreenConfigFixture.addOptions(list, false), [ScreenConfig.DATA, ScreenConfig.RUNS]);
    return true;
}

(:test)
function addOffersNothingAtEightScreens(logger as Logger) as Boolean {
    var list = [] as Array<ScreenConfig.Screen>;
    for (var i = 0; i < ScreenConfig.MAX_SCREENS; i++) {
        list = ScreenConfig.add(list, ScreenConfig.DATA, true);
    }
    ScreenConfigFixture.assertArray(ScreenConfigFixture.addOptions(list, true), []);
    return true;
}

(:test)
function defaultsDropMapWhereUnavailable(logger as Logger) as Boolean {
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(ScreenConfig.defaults(false)),
        [ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.DATA, ScreenConfig.RUNS]);
    return true;
}
