import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

const STATE_TEXTS = ["RUN", "UPLIFT"] as Array<String>;

function assertRowsEqual(actual as Array<ScreenRows.Row>, expected as Array<ScreenRows.Row>) as Void {
    Test.assertEqualMessage(actual.size(), expected.size(), "row count");
    for (var i = 0; i < expected.size(); i++) {
        Test.assertEqualMessage(actual[i].kind, expected[i].kind, "row " + i + " kind");
        Test.assertEqualMessage(actual[i].fonts.size(), expected[i].fonts.size(), "row " + i + " font count");
        for (var f = 0; f < expected[i].fonts.size(); f++) {
            Test.assertEqualMessage(actual[i].fonts[f], expected[i].fonts[f], "row " + i + " font " + f);
        }
        Test.assertEqualMessage(actual[i].samples.size(), expected[i].samples.size(), "row " + i + " sample count");
        for (var s = 0; s < expected[i].samples.size(); s++) {
            Test.assertEqualMessage(actual[i].samples[s], expected[i].samples[s], "row " + i + " sample " + s);
        }
    }
}

function defaultScreen(index as Number) as DataScreenRows.Plan {
    var screen = ScreenConfig.defaults(false)[index];
    return DataScreenRows.build(ScreenConfig.headerOf(screen), ScreenConfig.layoutOf(screen),
        ScreenConfig.fieldsOf(screen), ScreenConfig.nameOf(screen), STATE_TEXTS);
}

(:test)
function defaultCurrentRunHasTheOldViewsRows(logger as Logger) as Boolean {
    // As CurrentRunView built them.
    assertRowsEqual(defaultScreen(0).rows, [
        ScreenRows.badge(ScreenRows.LABEL_FONTS, ["RUN", "UPLIFT"] as Array<String>),
        ScreenRows.text(ScreenRows.HERO_FONTS, ["88.8"] as Array<String>),
        ScreenRows.text(ScreenRows.UNIT_FONTS, ["km/h"] as Array<String>),
        ScreenRows.divider(),
        ScreenRows.pair(ScreenRows.VALUE_FONTS, "8:88:88", "8888"),
        ScreenRows.pair(ScreenRows.LABEL_FONTS, "run time", "drop ft")
    ] as Array<ScreenRows.Row>);
    return true;
}

(:test)
function defaultSessionHasTheOldViewsRows(logger as Logger) as Boolean {
    // As SessionScreen builds them, titled with Rez.Strings.SessionTitle.
    assertRowsEqual(defaultScreen(1).rows, [
        ScreenRows.text(ScreenRows.TITLE_FONTS, ["SESSION"] as Array<String>),
        ScreenRows.divider(),
        ScreenRows.pair(ScreenRows.VALUE_FONTS, "888", "88888"),
        ScreenRows.pair(ScreenRows.LABEL_FONTS, "runs", "descent ft"),
        ScreenRows.divider(),
        ScreenRows.pair(ScreenRows.VALUE_FONTS, "888.8", "88:88:88"),
        ScreenRows.pair(ScreenRows.LABEL_FONTS, "max km/h", "ride time")
    ] as Array<ScreenRows.Row>);
    return true;
}

(:test)
function defaultHrAndSensorsHasTheOldViewsRows(logger as Logger) as Boolean {
    // As HrSensorsView built them.
    assertRowsEqual(defaultScreen(2).rows, [
        ScreenRows.text(ScreenRows.TITLE_FONTS, ["12:88"] as Array<String>),
        ScreenRows.text(ScreenRows.HERO_FONTS, ["888"] as Array<String>),
        ScreenRows.text(ScreenRows.UNIT_FONTS, ["bpm  Z5"] as Array<String>),
        ScreenRows.divider(),
        ScreenRows.pair(ScreenRows.VALUE_FONTS, "8888", "888"),
        ScreenRows.pair(ScreenRows.LABEL_FONTS, "W", "rpm")
    ] as Array<ScreenRows.Row>);
    return true;
}

(:test)
function defaultScreensDrawTheOldViewsParts(logger as Logger) as Boolean {
    var current = defaultScreen(0);
    assertNumbersEqual(current.roles, [DataScreenRows.ROLE_BADGE, DataScreenRows.ROLE_HERO, DataScreenRows.ROLE_UNIT, DataScreenRows.ROLE_DIVIDER,
        DataScreenRows.ROLE_VALUES, DataScreenRows.ROLE_LABELS] as Array<Number>);
    assertNumbersEqual(current.slotFields[1], [0] as Array<Number>);
    assertNumbersEqual(current.slotFields[4], [1, 2] as Array<Number>);
    Test.assertEqual(current.lastLabels, 5);

    var session = defaultScreen(1);
    assertNumbersEqual(session.roles, [DataScreenRows.ROLE_TITLE, DataScreenRows.ROLE_DIVIDER, DataScreenRows.ROLE_VALUES, DataScreenRows.ROLE_LABELS,
        DataScreenRows.ROLE_RULE, DataScreenRows.ROLE_VALUES, DataScreenRows.ROLE_LABELS] as Array<Number>);
    assertNumbersEqual(session.slotFields[5], [2, 3] as Array<Number>);
    Test.assertEqual(session.lastLabels, 6);

    var hr = defaultScreen(2);
    Test.assertEqual(hr.roles[0], DataScreenRows.ROLE_CLOCK);
    return true;
}

function assertNumbersEqual(actual as Array<Number>, expected as Array<Number>) as Void {
    Test.assertEqualMessage(actual.size(), expected.size(), "size");
    for (var i = 0; i < expected.size(); i++) {
        Test.assertEqualMessage(actual[i], expected[i], "item " + i);
    }
}

(:test)
function oneAndTwoFieldLayoutsAreStackedHeroes(logger as Logger) as Boolean {
    var one = DataScreenRows.build(ScreenConfig.HEADER_NONE, 1, [DataFields.RUN_MAX_SPEED] as Array<Number>,
        "Screen 1", STATE_TEXTS);
    assertRowsEqual(one.rows, [
        ScreenRows.text(ScreenRows.HERO_FONTS, ["888.8"] as Array<String>),
        ScreenRows.text(ScreenRows.UNIT_FONTS, ["max km/h"] as Array<String>)
    ] as Array<ScreenRows.Row>);
    Test.assertEqual(one.lastLabels, -1);

    var two = DataScreenRows.build(ScreenConfig.HEADER_TITLE, 2,
        [DataFields.SPEED, DataFields.HEART_RATE] as Array<Number>, "Screen 2", STATE_TEXTS);
    assertRowsEqual(two.rows, [
        ScreenRows.text(ScreenRows.TITLE_FONTS, ["SCREEN 2"] as Array<String>),
        ScreenRows.text(ScreenRows.HERO_FONTS, ["88.8"] as Array<String>),
        ScreenRows.text(ScreenRows.UNIT_FONTS, ["km/h"] as Array<String>),
        ScreenRows.divider(),
        ScreenRows.text(ScreenRows.HERO_FONTS, ["888"] as Array<String>),
        ScreenRows.text(ScreenRows.UNIT_FONTS, ["bpm  Z5"] as Array<String>)
    ] as Array<ScreenRows.Row>);
    assertNumbersEqual(two.roles, [DataScreenRows.ROLE_TITLE, DataScreenRows.ROLE_HERO, DataScreenRows.ROLE_UNIT, DataScreenRows.ROLE_RULE,
        DataScreenRows.ROLE_HERO, DataScreenRows.ROLE_UNIT] as Array<Number>);
    assertNumbersEqual(two.slotFields[4], [1] as Array<Number>);
    return true;
}

(:test)
function fourFieldsWithoutAHeaderStartWithTheFirstPair(logger as Logger) as Boolean {
    var plan = DataScreenRows.build(ScreenConfig.HEADER_NONE, 4, ScreenConfig.layoutDefaults(4), "Screen 1", STATE_TEXTS);
    assertNumbersEqual(plan.roles, [DataScreenRows.ROLE_VALUES, DataScreenRows.ROLE_LABELS, DataScreenRows.ROLE_RULE, DataScreenRows.ROLE_VALUES,
        DataScreenRows.ROLE_LABELS] as Array<Number>);
    return true;
}

(:test)
function missingOrUnknownFieldsFallBackToTheLayoutDefaults(logger as Logger) as Boolean {
    var plan = DataScreenRows.build(ScreenConfig.HEADER_NONE, 3, [99] as Array<Number>, "Screen 1", STATE_TEXTS);
    Test.assertEqual(plan.fields.size(), 3);
    assertNumbersEqual(plan.fields, ScreenConfig.layoutDefaults(3));
    return true;
}

(:test)
function anUnknownLayoutBuildsTheDefaultLayoutsRows(logger as Logger) as Boolean {
    // Every row's slots must be in range, so drawing can't index past the fields.
    var plan = DataScreenRows.build(ScreenConfig.HEADER_NONE, 9, [] as Array<Number>, "Screen 1", STATE_TEXTS);
    var expected = DataScreenRows.build(ScreenConfig.HEADER_NONE, ScreenConfig.DEFAULT_LAYOUT,
        [] as Array<Number>, "Screen 1", STATE_TEXTS);
    assertRowsEqual(plan.rows, expected.rows);
    for (var i = 0; i < plan.slotFields.size(); i++) {
        for (var s = 0; s < plan.slotFields[i].size(); s++) {
            Test.assert(plan.slotFields[i][s] < plan.fields.size());
        }
    }
    return true;
}

(:test)
function theTitleIsTheScreenNameInCapitals(logger as Logger) as Boolean {
    Test.assertEqual(DataScreenRows.titleText("HR & Sensors"), "HR & SENSORS");
    return true;
}

// --- Fitting every layout and header ---

// Rough font metrics, from a fēnix 7 (260 px) measured in the simulator, scaled for
// other screens: [height, digit width, punctuation/space width, letter width].
function fontMetrics(scale as Float) as Dictionary<Number, Array<Number> > {
    var fenix7 = {
        Graphics.FONT_XTINY => [19, 8, 4, 8],
        Graphics.FONT_TINY => [29, 12, 6, 11],
        Graphics.FONT_SMALL => [32, 13, 6, 12],
        Graphics.FONT_NUMBER_MILD => [60, 22, 9, 22],
        Graphics.FONT_NUMBER_MEDIUM => [73, 27, 11, 27]
    } as Dictionary<Number, Array<Number> >;
    var scaled = {} as Dictionary<Number, Array<Number> >;
    var keys = fenix7.keys();
    for (var k = 0; k < keys.size(); k++) {
        var m = fenix7[keys[k]] as Array<Number>;
        var s = [] as Array<Number>;
        for (var i = 0; i < m.size(); i++) {
            s.add((m[i] * scale + 0.5).toNumber());
        }
        scaled[keys[k]] = s;
    }
    return scaled;
}

function textWidth(text as String, metrics as Array<Number>) as Number {
    var w = 0;
    var chars = text.toCharArray();
    for (var i = 0; i < chars.size(); i++) {
        var c = chars[i];
        if (c >= '0' && c <= '9') {
            w += metrics[1];
        } else if (c == ':' || c == '.' || c == ' ') {
            w += metrics[2];
        } else {
            w += metrics[3];
        }
    }
    return w;
}

// As ScreenRows.measure, with the fake metrics in place of a Dc.
function fakeMeasure(width as Number, rows as Array<ScreenRows.Row>,
        metrics as Dictionary<Number, Array<Number> >) as Array<Array<Array<Number>>> {
    var sizes = [] as Array<Array<Array<Number>>>;
    for (var i = 0; i < rows.size(); i++) {
        var row = rows[i];
        var candidates = [] as Array<Array<Number>>;
        if (row.kind == ScreenRows.KIND_DIVIDER) {
            candidates.add([width / 40 + 1, 0] as Array<Number>);
        }
        for (var f = 0; f < row.fonts.size(); f++) {
            var m = metrics[row.fonts[f] as Number] as Array<Number>;
            var w = 0;
            for (var s = 0; s < row.samples.size(); s++) {
                var sw = textWidth(row.samples[s], m);
                if (sw > w) {
                    w = sw;
                }
            }
            if (row.kind == ScreenRows.KIND_PAIR) {
                w = 2 * w + width / 10;
            } else if (row.kind == ScreenRows.KIND_BADGE) {
                w += m[0];
            }
            candidates.add([m[0], w] as Array<Number>);
        }
        sizes.add(candidates);
    }
    return sizes;
}

// Every layout with every header, using the widest fields and names, fits the screen.
function assertEveryLayoutFits(width as Number, shape as Number, scale as Float,
        subscreen as Array<Number>?) as Void {
    var metrics = fontMetrics(scale);
    var widest = [DataFields.RIDE_TIME, DataFields.TOTAL_DESCENT, DataFields.RIDE_TIME,
        DataFields.TOTAL_DESCENT] as Array<Number>;
    for (var header = ScreenConfig.HEADER_NONE; header <= ScreenConfig.HEADER_TITLE; header++) {
        for (var layout = 1; layout <= 4; layout++) {
            var plan = DataScreenRows.build(header as ScreenConfig.Header, layout, widest.slice(0, layout),
                "HR & Sensors", STATE_TEXTS);
            var sizes = fakeMeasure(width, plan.rows, metrics);
            var slots = ScreenLayout.tryFit(width, width, shape, sizes, subscreen);
            Test.assertMessage(slots != null,
                "header " + header + " with " + layout + " fields doesn't fit " + width + " px");
            assertFits(width, width, shape, sizes, slots as Array<ScreenLayout.Slot>);
        }
    }
}

(:test)
function everyLayoutFitsASmallRoundScreen(logger as Logger) as Boolean {
    assertEveryLayoutFits(176, System.SCREEN_SHAPE_ROUND, 0.68, null);
    return true;
}

(:test)
function everyLayoutFitsAFenix7Screen(logger as Logger) as Boolean {
    assertEveryLayoutFits(260, System.SCREEN_SHAPE_ROUND, 1.0, null);
    return true;
}

(:test)
function everyLayoutFitsALargeAmoledScreen(logger as Logger) as Boolean {
    assertEveryLayoutFits(454, System.SCREEN_SHAPE_ROUND, 1.75, null);
    return true;
}

(:test)
function everyLayoutFitsASemiOctagonScreen(logger as Logger) as Boolean {
    // Roughly an Instinct 2: 176 px with a round sub-screen in the top-right corner.
    assertEveryLayoutFits(176, System.SCREEN_SHAPE_SEMI_OCTAGON, 0.68, [113, 0, 63, 63] as Array<Number>);
    return true;
}
