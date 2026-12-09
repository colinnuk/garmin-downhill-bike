import Toybox.Lang;
import Toybox.WatchUi;

// Settings → Data Screens: the rider's screen list, edited on the watch. Every
// rule is in ScreenConfig; the delegates here only call its operations, save the
// result, hand it to the recording delegate (if recording) and rebuild the menus.
// Actions that can't apply (Move Up on the first screen, Remove on the only one,
// Add Screen at 8 screens) are left out rather than refused.
module DataScreensMenu {

    // A screen's name as the menus show it.
    function screenName(screen as ScreenConfig.Screen) as String {
        var type = ScreenConfig.typeOf(screen);
        if (type == ScreenConfig.DATA) {
            return ScreenConfig.nameOf(screen);
        }
        return text(typeName(type));
    }

    function typeName(type as ScreenConfig.ScreenType) as ResourceId {
        if (type == ScreenConfig.DATA) {
            return Rez.Strings.DataScreen;
        }
        return type == ScreenConfig.RUNS ? Rez.Strings.RunsTitle : Rez.Strings.Map;
    }

    // "1 field", "3 fields".
    function layoutText(layout as Number) as String {
        if (layout == 1) {
            return text(Rez.Strings.OneField);
        }
        return Lang.format(text(Rez.Strings.FieldCount), [layout]);
    }

    function headerName(header as Number) as ResourceId {
        return [
            Rez.Strings.HeaderNone, Rez.Strings.HeaderState, Rez.Strings.HeaderClock, Rez.Strings.HeaderTitle
        ][header] as ResourceId;
    }

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }

    // Empties a menu that holds count items, so it can be built again in place
    // (it may be under another menu, so it can't simply be replaced).
    function clear(menu as WatchUi.Menu2, count as Number) as Void {
        for (var i = count - 1; i >= 0; i--) {
            menu.deleteItem(i);
        }
    }

    // The index of the item with this id, or null.
    function indexOf(ids as Array<Object>, id as Object) as Number? {
        for (var i = 0; i < ids.size(); i++) {
            if (ids[i].equals(id)) {
                return i;
            }
        }
        return null;
    }
}

// One item per screen in cycle order (data screens with an "N fields" sublabel),
// then Add Screen and Restore defaults.
class DataScreensMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _recording as RecordingDelegate?;
    private var _mapAvailable as Boolean;
    private var _screens as Array<ScreenConfig.Screen>;
    private var _menu as WatchUi.Menu2;
    private var _ids as Array<Object> = [] as Array<Object>;

    // recording is the recording delegate to hand edits to, or null before recording.
    function initialize(recording as RecordingDelegate?) {
        Menu2InputDelegate.initialize();
        _recording = recording;
        _mapAvailable = MapScreen.isAvailable();
        _screens = ScreenStore.load();
        _menu = new WatchUi.Menu2({:title => Rez.Strings.DataScreens});
        rebuild();
    }

    function getMenu() as WatchUi.Menu2 {
        return _menu;
    }

    function getScreens() as Array<ScreenConfig.Screen> {
        return _screens;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :add) {
            var delegate = new AddScreenDelegate(self, ScreenConfig.addOptions(_screens, _mapAvailable));
            WatchUi.pushView(delegate.getMenu(), delegate, WatchUi.SLIDE_LEFT);
        } else if (id == :restore) {
            WatchUi.pushView(
                new WatchUi.Confirmation(DataScreensMenu.text(Rez.Strings.RestoreScreensConfirm)),
                new RestoreScreensConfirmationDelegate(self),
                WatchUi.SLIDE_IMMEDIATE);
        } else if (id instanceof Number) {
            var editor = new ScreenEditorDelegate(self, id);
            WatchUi.pushView(editor.getMenu(), editor, WatchUi.SLIDE_LEFT);
        }
    }

    // Saves an edited list, hands it to recording and shows it.
    function commit(screens as Array<ScreenConfig.Screen>) as Void {
        _screens = screens;
        ScreenStore.save(screens);
        var recording = _recording;
        if (recording != null) {
            recording.setScreens(screens);
        }
        rebuild();
    }

    function add(type as ScreenConfig.ScreenType) as Void {
        commit(ScreenConfig.add(_screens, type, _mapAvailable));
    }

    function restoreDefaults() as Void {
        commit(ScreenConfig.defaults(_mapAvailable));
    }

    private function rebuild() as Void {
        DataScreensMenu.clear(_menu, _ids.size());
        _ids = [] as Array<Object>;
        for (var i = 0; i < _screens.size(); i++) {
            var screen = _screens[i];
            var sublabel = ScreenConfig.typeOf(screen) == ScreenConfig.DATA
                ? DataScreensMenu.layoutText(ScreenConfig.layoutOf(screen))
                : null;
            addItem(DataScreensMenu.screenName(screen), sublabel, i);
        }
        if (ScreenConfig.addOptions(_screens, _mapAvailable).size() > 0) {
            addItem(Rez.Strings.AddScreen, null, :add);
        }
        addItem(Rez.Strings.RestoreDefaults, null, :restore);
        WatchUi.requestUpdate();
    }

    private function addItem(label as String or ResourceId, sublabel as String?, id as Object) as Void {
        _menu.addItem(new WatchUi.MenuItem(label, sublabel, id, null));
        _ids.add(id);
    }
}

// Data screen, plus Runs and Map when they're not in the list (Map only where the
// watch has maps).
class AddScreenDelegate extends WatchUi.Menu2InputDelegate {

    private var _parent as DataScreensMenuDelegate;
    private var _menu as WatchUi.Menu2;

    function initialize(parent as DataScreensMenuDelegate, options as Array<ScreenConfig.ScreenType>) {
        Menu2InputDelegate.initialize();
        _parent = parent;
        _menu = new WatchUi.Menu2({:title => Rez.Strings.AddScreen});
        for (var i = 0; i < options.size(); i++) {
            _menu.addItem(new WatchUi.MenuItem(DataScreensMenu.typeName(options[i]), null, options[i], null));
        }
    }

    function getMenu() as WatchUi.Menu2 {
        return _menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        _parent.add(item.getId() as ScreenConfig.ScreenType);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// One screen, titled with its name. A data screen offers Layout, Header and
// Field 1..N; every screen offers Move Up / Move Down / Remove where they apply.
class ScreenEditorDelegate extends WatchUi.Menu2InputDelegate {

    private var _parent as DataScreensMenuDelegate;
    private var _index as Number;
    private var _menu as WatchUi.Menu2;
    private var _ids as Array<Object> = [] as Array<Object>;
    // The slot a field list is open for.
    private var _slot as Number = 0;

    function initialize(parent as DataScreensMenuDelegate, index as Number) {
        Menu2InputDelegate.initialize();
        _parent = parent;
        _index = index;
        _menu = new WatchUi.Menu2({:title => DataScreensMenu.screenName(screen())});
        rebuild();
    }

    function getMenu() as WatchUi.Menu2 {
        return _menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        var screen = screen();
        if (id == :layout) {
            var labels = [] as Array<String or ResourceId>;
            for (var layout = ScreenConfig.MIN_LAYOUT; layout <= ScreenConfig.MAX_LAYOUT; layout++) {
                labels.add(DataScreensMenu.layoutText(layout));
            }
            ChoiceDelegate.push(Rez.Strings.Layout, labels, [1, 2, 3, 4] as Array<Number>,
                ScreenConfig.layoutOf(screen), method(:setLayout));
        } else if (id == :header) {
            var labels = [] as Array<String or ResourceId>;
            var headers = [
                ScreenConfig.HEADER_NONE, ScreenConfig.HEADER_STATE, ScreenConfig.HEADER_CLOCK, ScreenConfig.HEADER_TITLE
            ] as Array<Number>;
            for (var i = 0; i < headers.size(); i++) {
                labels.add(DataScreensMenu.headerName(headers[i]));
            }
            ChoiceDelegate.push(Rez.Strings.Header, labels, headers, ScreenConfig.headerOf(screen), method(:setHeader));
        } else if (id == :moveUp) {
            move(-1);
        } else if (id == :moveDown) {
            move(1);
        } else if (id == :remove) {
            WatchUi.pushView(
                new WatchUi.Confirmation(DataScreensMenu.text(Rez.Strings.RemoveScreenConfirm)),
                new RemoveScreenConfirmationDelegate(self),
                WatchUi.SLIDE_IMMEDIATE);
        } else if (id instanceof Number) {
            _slot = id;
            var labels = [] as Array<String or ResourceId>;
            var fields = [] as Array<Number>;
            for (var i = 0; i < DataFields.ALL.size(); i++) {
                labels.add(DataFields.menuName(DataFields.ALL[i]));
                fields.add(DataFields.ALL[i]);
            }
            ChoiceDelegate.push(Lang.format(DataScreensMenu.text(Rez.Strings.FieldSlot), [id + 1]), labels, fields,
                ScreenConfig.fieldsOf(screen)[id], method(:setField));
        }
    }

    function setLayout(layout as Number) as Void {
        edit(ScreenConfig.setLayout(screen(), layout));
    }

    function setHeader(header as Number) as Void {
        edit(ScreenConfig.setHeader(screen(), header as ScreenConfig.Header));
    }

    function setField(field as Number) as Void {
        edit(ScreenConfig.setField(screen(), _slot, field as DataFields.Field));
    }

    // Removes this screen and returns to the Data Screens list. Called from the
    // confirmation's onResponse: the one pop there takes this editor off with it.
    function remove() as Void {
        _parent.commit(ScreenConfig.remove(_parent.getScreens(), _index));
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    private function screen() as ScreenConfig.Screen {
        return _parent.getScreens()[_index];
    }

    private function edit(screen as ScreenConfig.Screen) as Void {
        _parent.commit(ScreenConfig.replace(_parent.getScreens(), _index, screen));
        rebuild();
    }

    // The screen follows the move, so this editor stays on it.
    private function move(direction as Number) as Void {
        var id = direction < 0 ? :moveUp : :moveDown;
        _parent.commit(ScreenConfig.move(_parent.getScreens(), _index, direction));
        _index += direction;
        rebuild();
        // Keep the cursor on the same action, or the other one at either end.
        var focus = DataScreensMenu.indexOf(_ids, id);
        if (focus == null) {
            focus = DataScreensMenu.indexOf(_ids, direction < 0 ? :moveDown : :moveUp);
        }
        if (focus != null) {
            _menu.setFocus(focus);
        }
    }

    private function rebuild() as Void {
        DataScreensMenu.clear(_menu, _ids.size());
        _ids = [] as Array<Object>;
        var screen = screen();
        if (ScreenConfig.typeOf(screen) == ScreenConfig.DATA) {
            addItem(Rez.Strings.Layout, DataScreensMenu.layoutText(ScreenConfig.layoutOf(screen)), :layout);
            addItem(Rez.Strings.Header, DataScreensMenu.text(DataScreensMenu.headerName(ScreenConfig.headerOf(screen))), :header);
            var fields = ScreenConfig.fieldsOf(screen);
            for (var i = 0; i < fields.size(); i++) {
                addItem(Lang.format(DataScreensMenu.text(Rez.Strings.FieldSlot), [i + 1]),
                    DataScreensMenu.text(DataFields.menuName(fields[i] as DataFields.Field)), i);
            }
        }
        var list = _parent.getScreens();
        if (ScreenConfig.canMoveUp(list, _index)) {
            addItem(Rez.Strings.MoveUp, null, :moveUp);
        }
        if (ScreenConfig.canMoveDown(list, _index)) {
            addItem(Rez.Strings.MoveDown, null, :moveDown);
        }
        if (ScreenConfig.canRemove(list)) {
            addItem(Rez.Strings.Remove, null, :remove);
        }
        WatchUi.requestUpdate();
    }

    private function addItem(label as String or ResourceId, sublabel as String?, id as Object) as Void {
        _menu.addItem(new WatchUi.MenuItem(label, sublabel, id, null));
        _ids.add(id);
    }
}

// A plain list of choices (layouts, headers or fields), opening on the current
// one. Selecting one hands its value to onChoose and closes the list; BACK
// changes nothing.
class ChoiceDelegate extends WatchUi.Menu2InputDelegate {

    private var _onChoose as Method;

    static function push(title as String or ResourceId, labels as Array<String or ResourceId>,
            values as Array<Number>, current as Number, onChoose as Method) as Void {
        var focus = 0;
        var menu = new WatchUi.Menu2({:title => title});
        for (var i = 0; i < values.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(labels[i], null, values[i], null));
            if (values[i] == current) {
                focus = i;
            }
        }
        menu.setFocus(focus);
        WatchUi.pushView(menu, new ChoiceDelegate(onChoose), WatchUi.SLIDE_LEFT);
    }

    function initialize(onChoose as Method) {
        Menu2InputDelegate.initialize();
        _onChoose = onChoose;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        _onChoose.invoke(item.getId() as Number);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class RestoreScreensConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    private var _menu as DataScreensMenuDelegate;

    function initialize(menu as DataScreensMenuDelegate) {
        ConfirmationDelegate.initialize();
        _menu = menu;
    }

    // "No" returns to the list unchanged.
    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _menu.restoreDefaults();
        }
        return true;
    }
}

class RemoveScreenConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    private var _editor as ScreenEditorDelegate;

    function initialize(editor as ScreenEditorDelegate) {
        ConfirmationDelegate.initialize();
        _editor = editor;
    }

    // "No" returns to the editor unchanged.
    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _editor.remove();
        }
        return true;
    }
}
