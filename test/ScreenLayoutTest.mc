import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Test;

// A Current Run-style stack: badge, big speed, unit label, divider, two-column
// values and their labels. Each row lists candidate [height, width] sizes,
// largest first, roughly as a 260 px fēnix 7 measures them.
function currentRunRows() as Array<Array<Array<Number>>> {
    return [
        [[22, 70]],
        [[44, 84], [36, 70], [26, 58]],
        [[26, 50], [22, 42]],
        [[4, 0]],
        [[36, 150], [26, 120], [22, 100]],
        [[22, 140], [18, 120]]
    ] as Array<Array<Array<Number>>>;
}

// True when every row's box lies within the screen, inside the circle on round
// screens, clear of the rows either side, and within the half-width it was given.
function assertFits(width as Number, height as Number, shape as Number,
        rows as Array<Array<Array<Number>>>, slots as Array<ScreenLayout.Slot>) as Void {
    Test.assertEqual(slots.size(), rows.size());
    var r = width / 2.0;
    var previousBottom = 0;
    for (var i = 0; i < slots.size(); i++) {
        var slot = slots[i];
        var size = rows[i][slot.size];
        var top = slot.y - size[0] / 2;
        var bottom = top + size[0];
        var halfW = size[1] / 2;
        Test.assertMessage(top >= previousBottom, "row " + i + " overlaps the row above");
        Test.assertMessage(bottom <= height, "row " + i + " runs off the bottom");
        Test.assertMessage(halfW <= slot.halfWidth, "row " + i + " is wider than its space");
        if (shape == System.SCREEN_SHAPE_ROUND && halfW > 0) {
            var edges = [top, bottom] as Array<Number>;
            for (var e = 0; e < 2; e++) {
                var dx = halfW;
                var dy = edges[e] - r;
                Test.assertMessage(Math.sqrt(dx * dx + dy * dy) <= r, "row " + i + " is clipped by the bezel");
            }
        }
        previousBottom = bottom;
    }
}

(:test)
function aFenix7ScreenKeepsTheLargestFonts(logger as Logger) as Boolean {
    var rows = currentRunRows();
    var slots = ScreenLayout.fit(260, 260, System.SCREEN_SHAPE_ROUND, rows, null);
    assertFits(260, 260, System.SCREEN_SHAPE_ROUND, rows, slots);
    for (var i = 0; i < slots.size(); i++) {
        Test.assertEqual(slots[i].size, 0);
    }
    return true;
}

(:test)
function aSmallRoundScreenStepsDownToSmallerFonts(logger as Logger) as Boolean {
    var rows = currentRunRows();
    var slots = ScreenLayout.fit(176, 176, System.SCREEN_SHAPE_ROUND, rows, null);
    assertFits(176, 176, System.SCREEN_SHAPE_ROUND, rows, slots);
    Test.assertMessage(slots[1].size > 0, "speed should drop to a smaller font");
    return true;
}

(:test)
function aLargeAmoledScreenKeepsTheLargestFonts(logger as Logger) as Boolean {
    // Roughly how a 454 px Forerunner 965 measures the same rows.
    var rows = [
        [[38, 120]],
        [[80, 150], [64, 120], [48, 90]],
        [[44, 80], [38, 70]],
        [[4, 0]],
        [[64, 270], [48, 210], [38, 170]],
        [[38, 250], [32, 210]]
    ] as Array<Array<Array<Number>>>;
    var slots = ScreenLayout.fit(454, 454, System.SCREEN_SHAPE_ROUND, rows, null);
    assertFits(454, 454, System.SCREEN_SHAPE_ROUND, rows, slots);
    for (var i = 0; i < slots.size(); i++) {
        Test.assertEqual(slots[i].size, 0);
    }
    return true;
}

(:test)
function aSemiOctagonScreenKeepsClearOfTheSubscreen(logger as Logger) as Boolean {
    // Roughly an Instinct 2: 176 px with a round sub-screen in the top-right corner.
    var subscreen = [113, 0, 63, 63] as Array<Number>;
    var rows = [
        [[18, 50]],
        [[40, 60], [30, 50], [22, 40]],
        [[18, 34], [15, 30]],
        [[3, 0]],
        [[30, 110], [22, 90], [18, 76]],
        [[15, 110], [13, 96]]
    ] as Array<Array<Array<Number>>>;
    var slots = ScreenLayout.fit(176, 176, System.SCREEN_SHAPE_SEMI_OCTAGON, rows, subscreen);
    assertFits(176, 176, System.SCREEN_SHAPE_SEMI_OCTAGON, rows, slots);
    for (var i = 0; i < slots.size(); i++) {
        var size = rows[i][slots[i].size];
        var top = slots[i].y - size[0] / 2;
        if (top < subscreen[1] + subscreen[3]) {
            Test.assertMessage(88 + size[1] / 2 <= subscreen[0], "row " + i + " runs under the sub-screen");
        }
    }
    return true;
}

(:test)
function aScreenTooSmallForAnythingFallsBackToTheSmallestSizes(logger as Logger) as Boolean {
    var rows = currentRunRows();
    var slots = ScreenLayout.fit(100, 100, System.SCREEN_SHAPE_ROUND, rows, null);
    Test.assertEqual(slots.size(), rows.size());
    Test.assertEqual(slots[1].size, 2);
    Test.assertEqual(slots[4].size, 2);
    Test.assertEqual(slots[5].size, 1);
    return true;
}

// A Runs-style stack: title and divider, then copies of one run row sized to
// "#88  88:88  88.88 mi", fitted with as many run rows as the screen takes.
function assertMostRunRowsFit(width as Number, header as Array<Array<Array<Number>>>,
        runRow as Array<Array<Number>>) as Void {
    var count = ScreenLayout.mostRows(width, width, System.SCREEN_SHAPE_ROUND, header, runRow, null);
    Test.assertMessage(count >= 1, "no run row fits on " + width + " px");
    var rows = [] as Array<Array<Array<Number>>>;
    rows.addAll(header);
    for (var i = 0; i < count; i++) {
        rows.add(runRow);
    }
    assertFits(width, width, System.SCREEN_SHAPE_ROUND, rows,
        ScreenLayout.fit(width, width, System.SCREEN_SHAPE_ROUND, rows, null));
    rows.add(runRow);
    Test.assertMessage(ScreenLayout.tryFit(width, width, System.SCREEN_SHAPE_ROUND, rows, null) == null,
        "one more run row should not fit on " + width + " px");
}

(:test)
function runRowsFitASmallRoundScreen(logger as Logger) as Boolean {
    assertMostRunRowsFit(176,
        [[[22, 60], [19, 50], [16, 40]], [[5, 0]]] as Array<Array<Array<Number>>>,
        [[19, 150], [16, 130]] as Array<Array<Number>>);
    return true;
}

(:test)
function runRowsFitAFenix7Screen(logger as Logger) as Boolean {
    assertMostRunRowsFit(260,
        [[[30, 80], [26, 60], [22, 50]], [[7, 0]]] as Array<Array<Array<Number>>>,
        [[26, 190], [22, 160]] as Array<Array<Number>>);
    return true;
}

(:test)
function runRowsFitALargeAmoledScreen(logger as Logger) as Boolean {
    assertMostRunRowsFit(454,
        [[[48, 130], [40, 110], [34, 90]], [[12, 0]]] as Array<Array<Array<Number>>>,
        [[40, 330], [34, 290]] as Array<Array<Number>>);
    return true;
}
