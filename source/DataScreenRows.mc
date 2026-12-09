import Toybox.Lang;

// How a data screen is laid out: its ScreenRows rows (for fitting) and what each
// row draws, built from a header, a layout and the fields in its slots. Pure, so
// the layout rules are unit-tested; DataScreenView only fits and draws the plan.
//
//   header    None, a RUN/UPLIFT badge, the time of day, or the screen's name
//   1 field   hero value, its label as a unit line
//   2 fields  hero and unit line, rule, hero and unit line
//   3 fields  hero and unit line, divider, a pair of values over labels
//   4 fields  divider (below a header), a pair over labels, rule, a pair over labels
module DataScreenRows {

    enum Role {
        ROLE_BADGE,    // the RUN/UPLIFT pill
        ROLE_CLOCK,    // the time of day
        ROLE_TITLE,    // the screen's name
        ROLE_HERO,     // one field's value, large
        ROLE_UNIT,     // that field's label under it
        ROLE_DIVIDER,  // a rule with a column split down to the last label row
        ROLE_RULE,     // a rule with no column split
        ROLE_VALUES,   // two fields' values side by side
        ROLE_LABELS    // their labels, drawn with the values row above
    }

    class Plan {
        public var rows as Array<ScreenRows.Row> = [] as Array<ScreenRows.Row>;
        // Per row: its Role.
        public var roles as Array<Number> = [] as Array<Number>;
        // Per row: the field slots it shows ([i] for hero/unit, [i, j] for a pair).
        public var slotFields as Array<Array<Number> > = [] as Array<Array<Number> >;
        // The field id in each slot.
        public var fields as Array<Number> = [] as Array<Number>;
        // The last labels row, which a divider's column split reaches to, or -1.
        public var lastLabels as Number = -1;

        function initialize() {
        }

        function add(row as ScreenRows.Row, role as Role, slots as Array<Number>) as Void {
            if (role == ROLE_LABELS) {
                lastLabels = rows.size();
            }
            rows.add(row);
            roles.add(role);
            slotFields.add(slots);
        }
    }

    // stateTexts: the RUN and UPLIFT badge texts.
    function build(header as ScreenConfig.Header, layout as Number, fields as Array<Number>,
            name as String, stateTexts as Array<String>) as Plan {
        var plan = new Plan();
        plan.fields = slotFields(layout, fields);
        // slotFields repairs a bad layout; build the rows for the one it chose.
        layout = plan.fields.size();

        if (header == ScreenConfig.HEADER_STATE) {
            plan.add(ScreenRows.badge(ScreenRows.LABEL_FONTS, stateTexts), ROLE_BADGE, [] as Array<Number>);
        } else if (header == ScreenConfig.HEADER_CLOCK) {
            plan.add(ScreenRows.text(ScreenRows.TITLE_FONTS, [DataFields.sample(DataFields.CLOCK)] as Array<String>),
                ROLE_CLOCK, [] as Array<Number>);
        } else if (header == ScreenConfig.HEADER_TITLE) {
            plan.add(ScreenRows.text(ScreenRows.TITLE_FONTS, [titleText(name)] as Array<String>),
                ROLE_TITLE, [] as Array<Number>);
        }

        if (layout == 1) {
            addHero(plan, 0);
        } else if (layout == 2) {
            addHero(plan, 0);
            plan.add(ScreenRows.divider(), ROLE_RULE, [] as Array<Number>);
            addHero(plan, 1);
        } else if (layout == 3) {
            addHero(plan, 0);
            plan.add(ScreenRows.divider(), ROLE_DIVIDER, [] as Array<Number>);
            addPair(plan, 1);
        } else {
            if (header != ScreenConfig.HEADER_NONE) {
                plan.add(ScreenRows.divider(), ROLE_DIVIDER, [] as Array<Number>);
            }
            addPair(plan, 0);
            plan.add(ScreenRows.divider(), ROLE_RULE, [] as Array<Number>);
            addPair(plan, 2);
        }
        return plan;
    }

    // Titles are drawn in capitals, like the app's other screen titles.
    function titleText(name as String) as String {
        return name.toUpper();
    }

    // The field in each of the layout's slots: unknown or missing ones take the
    // layout's default for that slot.
    function slotFields(layout as Number, fields as Array<Number>) as Array<Number> {
        if (layout < ScreenConfig.MIN_LAYOUT || layout > ScreenConfig.MAX_LAYOUT) {
            layout = ScreenConfig.DEFAULT_LAYOUT;
        }
        var result = ScreenConfig.layoutDefaults(layout);
        for (var i = 0; i < result.size() && i < fields.size(); i++) {
            if (DataFields.isField(fields[i])) {
                result[i] = fields[i];
            }
        }
        return result;
    }

    function addHero(plan as Plan, slot as Number) as Void {
        var field = plan.fields[slot] as DataFields.Field;
        plan.add(ScreenRows.text(ScreenRows.HERO_FONTS, [DataFields.sample(field)] as Array<String>),
            ROLE_HERO, [slot] as Array<Number>);
        plan.add(ScreenRows.text(ScreenRows.UNIT_FONTS, [DataFields.labelSample(field)] as Array<String>),
            ROLE_UNIT, [slot] as Array<Number>);
    }

    function addPair(plan as Plan, slot as Number) as Void {
        var left = plan.fields[slot] as DataFields.Field;
        var right = plan.fields[slot + 1] as DataFields.Field;
        var slots = [slot, slot + 1] as Array<Number>;
        plan.add(ScreenRows.pair(ScreenRows.VALUE_FONTS, DataFields.sample(left), DataFields.sample(right)),
            ROLE_VALUES, slots);
        plan.add(ScreenRows.pair(ScreenRows.LABEL_FONTS, DataFields.labelSample(left), DataFields.labelSample(right)),
            ROLE_LABELS, slots);
    }
}
