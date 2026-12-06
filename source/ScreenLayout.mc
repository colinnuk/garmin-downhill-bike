import Toybox.Lang;
import Toybox.Math;
import Toybox.System;

// Fits a vertical stack of rows (text, badges, dividers) onto the screen: picks the
// largest sizes that fit and centres the stack, keeping every row inside the
// screen's shape. Pure geometry, so the views pass in what they measured.
module ScreenLayout {

    // Where one row goes: its centre y, the index of the candidate size picked for
    // it, and the half-width available to it either side of the screen's centre.
    class Slot {
        public var y as Number;
        public var size as Number;
        public var halfWidth as Number;

        function initialize(y as Number, size as Number, halfWidth as Number) {
            self.y = y;
            self.size = size;
            self.halfWidth = halfWidth;
        }
    }

    // rows: for each row, candidate [height, width] sizes from largest to smallest.
    // All rows step down together until the stack fits; if nothing fits, the
    // smallest sizes are used anyway.
    // obstruction: an [x, y, w, h] area to keep clear of (Instinct's sub-screen), or null.
    function fit(width as Number, height as Number, shape as Number,
            rows as Array<Array<Array<Number>>>, obstruction as Array<Number>?) as Array<Slot> {
        var slots = tryFit(width, height, shape, rows, obstruction);
        if (slots != null) {
            return slots;
        }
        var tiers = tierCount(rows);
        var smallest = 0;
        for (var i = 0; i < rows.size(); i++) {
            smallest += sizeAt(rows[i], tiers - 1)[0];
        }
        return place(width, height, shape, rows, tiers - 1, 0, (height - smallest) / 2, obstruction, true) as Array<Slot>;
    }

    // As fit, but null when the stack doesn't fit at any size.
    function tryFit(width as Number, height as Number, shape as Number,
            rows as Array<Array<Array<Number>>>, obstruction as Array<Number>?) as Array<Slot>? {
        var tiers = tierCount(rows);
        var margin = height * 3 / 100;
        var slots = null as Array<Slot>?;
        for (var tier = 0; tier < tiers; tier++) {
            var total = 0;
            for (var i = 0; i < rows.size(); i++) {
                total += sizeAt(rows[i], tier)[0];
            }
            var spare = height - 2 * margin - total;
            if (spare < 0) {
                continue;
            }
            // Spread rows into any spare height, closing the gaps until the stack fits.
            var gap = spare / (rows.size() + 1);
            if (gap > height / 25) {
                gap = height / 25;
            }
            for (; gap >= 0; gap--) {
                var stack = total + gap * (rows.size() - 1);
                slots = place(width, height, shape, rows, tier, gap, (height - stack) / 2, obstruction, false);
                if (slots != null) {
                    return slots;
                }
            }
            var top = (height - total) / 2;
            // Slide the packed stack down, away from an obstruction at the top.
            while (obstruction != null && top < height - margin - total) {
                top += 2;
                slots = place(width, height, shape, rows, tier, 0, top, obstruction, false);
                if (slots != null) {
                    return slots;
                }
            }
        }
        return null;
    }

    // How many copies of repeated fit below the header rows, at most (0 if none).
    function mostRows(width as Number, height as Number, shape as Number,
            header as Array<Array<Array<Number>>>, repeated as Array<Array<Number>>,
            obstruction as Array<Number>?) as Number {
        var rows = [] as Array<Array<Array<Number>>>;
        rows.addAll(header);
        var count = 0;
        while (true) {
            rows.add(repeated);
            if (tryFit(width, height, shape, rows, obstruction) == null) {
                return count;
            }
            count++;
        }
        return count;
    }

    function tierCount(rows as Array<Array<Array<Number>>>) as Number {
        var tiers = 1;
        for (var i = 0; i < rows.size(); i++) {
            if (rows[i].size() > tiers) {
                tiers = rows[i].size();
            }
        }
        return tiers;
    }

    // The stack at one tier from top down, or null if a row is too wide for its
    // space (unless force is set).
    function place(width as Number, height as Number, shape as Number,
            rows as Array<Array<Array<Number>>>, tier as Number, gap as Number, top as Number,
            obstruction as Array<Number>?, force as Boolean) as Array<Slot>? {
        var slots = [] as Array<Slot>;
        for (var i = 0; i < rows.size(); i++) {
            var size = sizeAt(rows[i], tier);
            var bottom = top + size[0];
            var halfWidth = availableHalfWidth(width, height, shape, top, bottom, obstruction);
            if (size[1] / 2 > halfWidth && !force) {
                return null;
            }
            slots.add(new Slot(top + size[0] / 2, tier < rows[i].size() ? tier : rows[i].size() - 1, halfWidth));
            top = bottom + gap;
        }
        return slots;
    }

    function sizeAt(row as Array<Array<Number>>, tier as Number) as Array<Number> {
        return row[tier < row.size() ? tier : row.size() - 1];
    }

    // How far either side of the centre a row spanning top..bottom can reach.
    function availableHalfWidth(width as Number, height as Number, shape as Number,
            top as Number, bottom as Number, obstruction as Array<Number>?) as Number {
        var cx = width / 2;
        var inset = width * 3 / 100;
        var half = cx - inset;
        if (shape == System.SCREEN_SHAPE_ROUND) {
            var r = width / 2.0;
            var cy = height / 2.0;
            var d = (top - cy).abs();
            if ((bottom - cy).abs() > d) {
                d = (bottom - cy).abs();
            }
            half = d >= r ? 0 : (Math.sqrt(r * r - d * d) - inset).toNumber();
        } else if (shape == System.SCREEN_SHAPE_SEMI_OCTAGON) {
            // Corners cut at 45°, a little shallower than a regular octagon's.
            var chamfer = width * 20 / 100;
            var edgeDistance = top < height - bottom ? top : height - bottom;
            if (edgeDistance < chamfer) {
                half -= chamfer - edgeDistance;
            }
        }
        if (obstruction != null && obstruction[0] > cx
                && top < obstruction[1] + obstruction[3] && bottom > obstruction[1]) {
            var clear = obstruction[0] - cx - inset;
            if (clear < half) {
                half = clear;
            }
        }
        return half < 0 ? 0 : half;
    }
}
