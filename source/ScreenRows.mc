import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Screens as a vertical stack of rows: measured on this device with each row's
// candidate fonts, fitted to the screen by ScreenLayout, then drawn.
module ScreenRows {

    enum Kind {
        KIND_TEXT,    // one centred line
        KIND_PAIR,    // two columns either side of the centre
        KIND_BADGE,   // a centred pill
        KIND_DIVIDER  // a horizontal rule
    }

    // One row: its kind, candidate fonts from largest to smallest, and the widest
    // text it is expected to show (one string, or left and right for a pair).
    class Row {
        public var kind as Kind;
        public var fonts as Array<Graphics.FontDefinition>;
        public var samples as Array<String>;

        function initialize(kind as Kind, fonts as Array<Graphics.FontDefinition>, samples as Array<String>) {
            self.kind = kind;
            self.fonts = fonts;
            self.samples = samples;
        }
    }

    function text(fonts as Array<Graphics.FontDefinition>, samples as Array<String>) as Row {
        return new Row(KIND_TEXT, fonts, samples);
    }

    function pair(fonts as Array<Graphics.FontDefinition>, left as String, right as String) as Row {
        return new Row(KIND_PAIR, fonts, [left, right] as Array<String>);
    }

    function badge(fonts as Array<Graphics.FontDefinition>, samples as Array<String>) as Row {
        return new Row(KIND_BADGE, fonts, samples);
    }

    function divider() as Row {
        return new Row(KIND_DIVIDER, [] as Array<Graphics.FontDefinition>, [] as Array<String>);
    }

    // Big readings, then smaller fallbacks for screens where they don't fit.
    const VALUE_FONTS = [Graphics.FONT_NUMBER_MILD, Graphics.FONT_SMALL, Graphics.FONT_TINY] as Array<Graphics.FontDefinition>;
    const HERO_FONTS = [Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD, Graphics.FONT_SMALL] as Array<Graphics.FontDefinition>;
    const TITLE_FONTS = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>;
    const UNIT_FONTS = [Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>;
    const LABEL_FONTS = [Graphics.FONT_XTINY] as Array<Graphics.FontDefinition>;

    // Where each row goes on this screen.
    function fit(dc as Dc, rows as Array<Row>) as Array<ScreenLayout.Slot> {
        return ScreenLayout.fit(dc.getWidth(), dc.getHeight(),
            System.getDeviceSettings().screenShape as Number, measure(dc, rows), subscreen());
    }

    // How many copies of repeated fit on this screen below the header rows.
    function mostRows(dc as Dc, header as Array<Row>, repeated as Row) as Number {
        return ScreenLayout.mostRows(dc.getWidth(), dc.getHeight(),
            System.getDeviceSettings().screenShape as Number, measure(dc, header),
            measure(dc, [repeated] as Array<Row>)[0], subscreen());
    }

    // Each row's candidate [height, width] sizes on this device, largest first.
    function measure(dc as Dc, rows as Array<Row>) as Array<Array<Array<Number>>> {
        var columnGap = dc.getWidth() / 10;
        var sizes = [] as Array<Array<Array<Number>>>;
        for (var i = 0; i < rows.size(); i++) {
            var row = rows[i];
            var candidates = [] as Array<Array<Number>>;
            if (row.kind == KIND_DIVIDER) {
                candidates.add([dc.getHeight() / 40 + 1, 0] as Array<Number>);
            }
            for (var f = 0; f < row.fonts.size(); f++) {
                var font = row.fonts[f];
                var h = dc.getFontHeight(font);
                var w = 0;
                for (var s = 0; s < row.samples.size(); s++) {
                    var sw = dc.getTextWidthInPixels(row.samples[s], font);
                    if (sw > w) {
                        w = sw;
                    }
                }
                if (row.kind == KIND_PAIR) {
                    w = 2 * w + columnGap;
                } else if (row.kind == KIND_BADGE) {
                    w += h;
                }
                candidates.add([h, w] as Array<Number>);
            }
            sizes.add(candidates);
        }
        return sizes;
    }

    // Instinct-style sub-screen as [x, y, w, h], or null.
    function subscreen() as Array<Number>? {
        if (WatchUi has :getSubscreen) {
            var box = WatchUi.getSubscreen();
            if (box != null) {
                return [box.x, box.y, box.width, box.height] as Array<Number>;
            }
        }
        return null;
    }

    function fontFor(row as Row, slot as ScreenLayout.Slot) as Graphics.FontDefinition {
        return row.fonts[slot.size];
    }

    function clear(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
    }

    function drawText(dc as Dc, row as Row, slot as ScreenLayout.Slot, value as String,
            color as Graphics.ColorType) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, slot.y, fontFor(row, slot), value,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Values over their labels in two columns, the columns placed to suit the
    // narrower of the two rows.
    function drawFields(dc as Dc, valueRow as Row, valueSlot as ScreenLayout.Slot,
            labelRow as Row, labelSlot as ScreenLayout.Slot,
            values as Array<String>, labels as Array<String>) as Void {
        var white = Graphics.COLOR_WHITE;
        var grey = Graphics.COLOR_LT_GRAY;
        drawColoredFields(dc, valueRow, valueSlot, labelRow, labelSlot, values, labels,
            [white, white] as Array<Graphics.ColorType>, [grey, grey] as Array<Graphics.ColorType>);
    }

    // As drawFields, with each column's value and label colour.
    function drawColoredFields(dc as Dc, valueRow as Row, valueSlot as ScreenLayout.Slot,
            labelRow as Row, labelSlot as ScreenLayout.Slot,
            values as Array<String>, labels as Array<String>,
            valueColors as Array<Graphics.ColorType>, labelColors as Array<Graphics.ColorType>) as Void {
        var cx = dc.getWidth() / 2;
        var half = valueSlot.halfWidth < labelSlot.halfWidth ? valueSlot.halfWidth : labelSlot.halfWidth;
        var xs = [cx - half / 2, cx + half / 2] as Array<Number>;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        for (var i = 0; i < 2; i++) {
            dc.setColor(valueColors[i], Graphics.COLOR_TRANSPARENT);
            dc.drawText(xs[i], valueSlot.y, fontFor(valueRow, valueSlot), values[i], center);
            dc.setColor(labelColors[i], Graphics.COLOR_TRANSPARENT);
            dc.drawText(xs[i], labelSlot.y, fontFor(labelRow, labelSlot), labels[i], center);
        }
    }

    // A horizontal rule at the divider, and a vertical one from it down to the
    // bottom of the last label row to split the columns.
    function drawDivider(dc as Dc, slot as ScreenLayout.Slot, labelRow as Row,
            lastLabelSlot as ScreenLayout.Slot) as Void {
        var cx = dc.getWidth() / 2;
        var reach = slot.halfWidth * 85 / 100;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx - reach, slot.y, cx + reach, slot.y);
        dc.drawLine(cx, slot.y, cx, lastLabelSlot.y + dc.getFontHeight(fontFor(labelRow, lastLabelSlot)) / 2);
    }

    // A rule across the screen with no column split.
    function drawRule(dc as Dc, slot as ScreenLayout.Slot) as Void {
        var cx = dc.getWidth() / 2;
        var reach = slot.halfWidth * 85 / 100;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx - reach, slot.y, cx + reach, slot.y);
    }

    // A filled pill with dark text, centred on the row.
    function drawBadge(dc as Dc, row as Row, slot as ScreenLayout.Slot, value as String,
            color as Graphics.ColorType) as Void {
        var font = fontFor(row, slot);
        var h = dc.getFontHeight(font);
        var w = dc.getTextWidthInPixels(value, font) + h;
        var cx = dc.getWidth() / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - w / 2, slot.y - h / 2, w, h, h / 2);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, slot.y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
