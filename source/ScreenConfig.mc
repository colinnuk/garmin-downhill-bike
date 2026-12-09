import Toybox.Lang;

// The rider's list of data screens, in the order UP/DOWN cycles them, and every
// rule for editing, storing and validating it. Entries are plain Dictionaries
// with String keys, so they go to Application.Storage as they are:
//   {"type" => DATA, "name" => "Session", "header" => HEADER_TITLE, "layout" => 4, "fields" => [ids]}
//   {"type" => RUNS}
//   {"type" => MAP}
// A layout is its field count, 1 to 4. Map availability is always passed in, so
// this module needs no WatchUi and can be unit-tested. Operations never change
// their arguments; they return an updated copy.
module ScreenConfig {

    typedef Screen as Dictionary<String, Number or String or Array<Number> >;

    // Persisted: never renumber.
    enum ScreenType {
        DATA = 0,
        RUNS = 1,
        MAP = 2
    }

    // Persisted: never renumber.
    enum Header {
        HEADER_NONE = 0,
        HEADER_STATE = 1,
        HEADER_CLOCK = 2,
        HEADER_TITLE = 3
    }

    const MIN_LAYOUT = 1;
    const MAX_LAYOUT = 4;
    const MAX_SCREENS = 8;

    const STORAGE_KEY = "screens";
    const VERSION = 1;

    // Used where a stored layout or header can't be read.
    const DEFAULT_LAYOUT = 3;
    const DEFAULT_HEADER = HEADER_CLOCK;

    // The fields a layout starts with, indexed by layout - 1.
    const LAYOUT_FIELDS = [
        [DataFields.SPEED],
        [DataFields.SPEED, DataFields.RUN_TIME],
        [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP],
        [DataFields.RUNS, DataFields.TOTAL_DESCENT, DataFields.SESSION_MAX_SPEED, DataFields.RIDE_TIME]
    ] as Array<Array<Number> >;

    // --- Building screens ---

    function dataScreen(name as String, header as Header, layout as Number, fields as Array<Number>) as Screen {
        return {
            "type" => DATA,
            "name" => name,
            "header" => header,
            "layout" => layout,
            "fields" => fields
        } as Screen;
    }

    function screenOf(type as ScreenType) as Screen {
        return {"type" => type} as Screen;
    }

    // Today's five screens; Map only where the watch has maps.
    function defaults(mapAvailable as Boolean) as Array<Screen> {
        var list = [
            dataScreen("Current Run", HEADER_STATE, 3, [DataFields.SPEED, DataFields.RUN_TIME, DataFields.RUN_DROP] as Array<Number>),
            dataScreen("Session", HEADER_TITLE, 4, layoutDefaults(4)),
            dataScreen("HR & Sensors", HEADER_CLOCK, 3, [DataFields.HEART_RATE, DataFields.POWER, DataFields.CADENCE] as Array<Number>),
            screenOf(RUNS)
        ] as Array<Screen>;
        if (mapAvailable) {
            list.add(screenOf(MAP));
        }
        return list;
    }

    // A fresh copy of the fields a layout starts with.
    function layoutDefaults(layout as Number) as Array<Number> {
        return LAYOUT_FIELDS[layout - 1].slice(0, null);
    }

    // --- Editing the list ---

    // The list with a new screen of this type on the end: a data screen named
    // "Screen N" with a Clock header and 3 fields, or Runs or Map. Unchanged if
    // that screen can't be added (see canAdd).
    function add(list as Array<Screen>, type as ScreenType, mapAvailable as Boolean) as Array<Screen> {
        if (!canAdd(list, type, mapAvailable)) {
            return list;
        }
        var screen = type == DATA
            ? dataScreen(unusedName(list), HEADER_CLOCK, 3, layoutDefaults(3))
            : screenOf(type);
        var result = list.slice(0, null);
        result.add(screen);
        return result;
    }

    // The list without the screen at index; unchanged if it's the only one.
    function remove(list as Array<Screen>, index as Number) as Array<Screen> {
        if (!canRemove(list)) {
            return list;
        }
        var result = [] as Array<Screen>;
        for (var i = 0; i < list.size(); i++) {
            if (i != index) {
                result.add(list[i]);
            }
        }
        return result;
    }

    // The list with the screen at index swapped with its neighbour: direction
    // -1 moves it up (earlier), 1 down. Unchanged off either end.
    function move(list as Array<Screen>, index as Number, direction as Number) as Array<Screen> {
        var other = index + direction;
        if (other < 0 || other >= list.size()) {
            return list;
        }
        var result = list.slice(0, null);
        result[index] = list[other];
        result[other] = list[index];
        return result;
    }

    // The list with the screen at index replaced, e.g. by an edited copy.
    function replace(list as Array<Screen>, index as Number, screen as Screen) as Array<Screen> {
        var result = list.slice(0, null);
        result[index] = screen;
        return result;
    }

    // --- Editing a data screen ---

    // The screen with a new layout, keeping its first fields and filling any new
    // slots from that layout's defaults.
    function setLayout(screen as Screen, layout as Number) as Screen {
        var fields = layoutDefaults(layout);
        var current = fieldsOf(screen);
        for (var i = 0; i < fields.size() && i < current.size(); i++) {
            fields[i] = current[i];
        }
        return dataScreen(nameOf(screen), headerOf(screen), layout, fields);
    }

    function setHeader(screen as Screen, header as Header) as Screen {
        return dataScreen(nameOf(screen), header, layoutOf(screen), fieldsOf(screen).slice(0, null));
    }

    // The screen with field in slot (0-based).
    function setField(screen as Screen, slot as Number, field as DataFields.Field) as Screen {
        var fields = fieldsOf(screen).slice(0, null);
        fields[slot] = field;
        return dataScreen(nameOf(screen), headerOf(screen), layoutOf(screen), fields);
    }

    // --- What the editor offers ---

    function canMoveUp(list as Array<Screen>, index as Number) as Boolean {
        return index > 0;
    }

    function canMoveDown(list as Array<Screen>, index as Number) as Boolean {
        return index < list.size() - 1;
    }

    // The screen types Add Screen offers, in menu order; none at MAX_SCREENS.
    function addOptions(list as Array<Screen>, mapAvailable as Boolean) as Array<ScreenType> {
        var options = [] as Array<ScreenType>;
        var types = [DATA, RUNS, MAP] as Array<ScreenType>;
        for (var i = 0; i < types.size(); i++) {
            if (canAdd(list, types[i], mapAvailable)) {
                options.add(types[i]);
            }
        }
        return options;
    }

    function canAdd(list as Array<Screen>, type as ScreenType, mapAvailable as Boolean) as Boolean {
        if (list.size() >= MAX_SCREENS) {
            return false;
        }
        if (type == MAP && !mapAvailable) {
            return false;
        }
        return type == DATA || !contains(list, type);
    }

    function canRemove(list as Array<Screen>) as Boolean {
        return list.size() > 1;
    }

    // --- Storage ---

    // What goes to Application.Storage under STORAGE_KEY.
    function toStorage(list as Array<Screen>) as Dictionary<String, Number or Array<Screen> > {
        return {"version" => VERSION, "screens" => list} as Dictionary<String, Number or Array<Screen> >;
    }

    // The list from what was stored, repaired where it can be and the defaults
    // where it can't. Never throws, whatever raw holds.
    function load(raw as Object?, mapAvailable as Boolean) as Array<Screen> {
        if (!(raw instanceof Dictionary)) {
            return defaults(mapAvailable);
        }
        var stored = raw as Dictionary;
        var version = stored.get("version");
        var screens = stored.get("screens");
        if (!(version instanceof Number) || version != VERSION || !(screens instanceof Array)) {
            return defaults(mapAvailable);
        }
        var entries = screens as Array<Object?>;
        var list = [] as Array<Screen>;
        for (var i = 0; i < entries.size() && list.size() < MAX_SCREENS; i++) {
            var screen = loadScreen(entries[i], list, mapAvailable);
            if (screen != null) {
                list.add(screen);
            }
        }
        return list.size() == 0 ? defaults(mapAvailable) : list;
    }

    // One stored entry, repaired, or null to drop it.
    function loadScreen(entry as Object?, list as Array<Screen>, mapAvailable as Boolean) as Screen? {
        if (!(entry instanceof Dictionary)) {
            return null;
        }
        var stored = entry as Dictionary;
        var type = stored.get("type");
        if (!(type instanceof Number)) {
            return null;
        }
        if (type == RUNS || (type == MAP && mapAvailable)) {
            return contains(list, type as ScreenType) ? null : screenOf(type as ScreenType);
        }
        if (type != DATA) {
            return null;
        }
        var name = stored.get("name");
        var header = stored.get("header");
        var layout = stored.get("layout");
        if (!(layout instanceof Number) || layout < MIN_LAYOUT || layout > MAX_LAYOUT) {
            layout = DEFAULT_LAYOUT;
        }
        if (!(header instanceof Number) || header < HEADER_NONE || header > HEADER_TITLE) {
            header = DEFAULT_HEADER;
        }
        var fields = layoutDefaults(layout as Number);
        var storedFields = stored.get("fields");
        if (storedFields instanceof Array) {
            var given = storedFields as Array;
            for (var i = 0; i < fields.size() && i < given.size(); i++) {
                var field = given[i];
                if (field instanceof Number && DataFields.isField(field)) {
                    fields[i] = field;
                }
            }
        }
        return dataScreen(name instanceof String ? name : unusedName(list), header as Header, layout as Number, fields);
    }

    // --- Cycling ---

    // The screen after index, wrapping to the first.
    function next(index as Number, size as Number) as Number {
        return (index + 1) % size;
    }

    // The screen before index, wrapping to the last.
    function previous(index as Number, size as Number) as Number {
        return (index + size - 1) % size;
    }

    // Index kept inside a list of size screens, e.g. after a removal.
    function clamp(index as Number, size as Number) as Number {
        if (index >= size) {
            return size - 1;
        }
        return index < 0 ? 0 : index;
    }

    // Whether the list already has a screen of this type.
    function contains(list as Array<Screen>, type as ScreenType) as Boolean {
        for (var i = 0; i < list.size(); i++) {
            if (typeOf(list[i]) == type) {
                return true;
            }
        }
        return false;
    }

    // "Screen N" with the lowest N >= 1 no data screen in the list is named.
    function unusedName(list as Array<Screen>) as String {
        for (var n = 1; ; n++) {
            var name = "Screen " + n;
            var taken = false;
            for (var i = 0; i < list.size() && !taken; i++) {
                taken = typeOf(list[i]) == DATA && nameOf(list[i]).equals(name);
            }
            if (!taken) {
                return name;
            }
        }
    }

    // --- Reading screens ---

    function typeOf(screen as Screen) as ScreenType {
        return screen["type"] as ScreenType;
    }

    function nameOf(screen as Screen) as String {
        return screen["name"] as String;
    }

    function headerOf(screen as Screen) as Header {
        return screen["header"] as Header;
    }

    function layoutOf(screen as Screen) as Number {
        return screen["layout"] as Number;
    }

    function fieldsOf(screen as Screen) as Array<Number> {
        return screen["fields"] as Array<Number>;
    }
}
