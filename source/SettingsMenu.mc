import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// The on-watch Settings menu: Data Screens (see DataScreensMenu), Uplift
// Detection (the four thresholds) and Run Alerts.
// Edits write the same properties as the phone settings, then apply at once
// through DownhillMtbApp.applySettings(), since Properties.setValue doesn't fire
// onSettingsChanged(). The picker maths lives in SettingsValues.
module SettingsMenu {

    // Opened from the GPS-wait screen (MENU) and from the START menu while recording.
    // BACK pops it, returning to wherever it was opened from. recording is the
    // recording delegate that Data Screens edits go to, or null before recording.
    function push(recording as RecordingDelegate?) as Void {
        var menu = new WatchUi.Menu2({:title => Rez.Strings.Settings});
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.DataScreens, null, :screens, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.UpliftDetection, null, :uplift, null));
        menu.addItem(new WatchUi.ToggleMenuItem(Rez.Strings.RunAlerts, null, :runAlerts, RunAlerts.loadSetting(), null));
        WatchUi.pushView(menu, new SettingsMenuDelegate(recording), WatchUi.SLIDE_LEFT);
    }

    function apply() as Void {
        (Application.getApp() as DownhillMtbApp).applySettings();
    }

    function storedValue(setting as SettingsValues.Setting) as Object? {
        return Properties.getValue(SettingsValues.key(setting));
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _recording as RecordingDelegate?;

    function initialize(recording as RecordingDelegate?) {
        Menu2InputDelegate.initialize();
        _recording = recording;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :screens) {
            var delegate = new DataScreensMenuDelegate(_recording);
            WatchUi.pushView(delegate.getMenu(), delegate, WatchUi.SLIDE_LEFT);
        } else if (id == :uplift) {
            var delegate = new UpliftMenuDelegate();
            WatchUi.pushView(delegate.getMenu(), delegate, WatchUi.SLIDE_LEFT);
        } else if (id == :runAlerts) {
            // The toggle has already flipped when this is called.
            Properties.setValue("runAlerts", (item as WatchUi.ToggleMenuItem).isEnabled());
            SettingsMenu.apply();
        }
    }
}

// Climb rate, Uplift speed, Hold time, Resume speed (current value as sublabel),
// then Restore defaults.
class UpliftMenuDelegate extends WatchUi.Menu2InputDelegate {

    private const LABELS = [
        Rez.Strings.ClimbRate, Rez.Strings.UpliftSpeed, Rez.Strings.HoldTime, Rez.Strings.ResumeSpeed
    ] as Array<ResourceId>;

    private var _menu as WatchUi.Menu2;
    private var _items as Array<WatchUi.MenuItem> = [] as Array<WatchUi.MenuItem>;

    function initialize() {
        Menu2InputDelegate.initialize();
        _menu = new WatchUi.Menu2({:title => Rez.Strings.UpliftDetection});
        for (var i = 0; i < SettingsValues.SETTINGS.size(); i++) {
            var setting = SettingsValues.SETTINGS[i];
            var item = new WatchUi.MenuItem(LABELS[setting], sublabel(setting), setting, null);
            _items.add(item);
            _menu.addItem(item);
        }
        _menu.addItem(new WatchUi.MenuItem(Rez.Strings.RestoreDefaults, null, :restore, null));
    }

    function getMenu() as WatchUi.Menu2 {
        return _menu;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :restore) {
            WatchUi.pushView(
                new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.RestoreDefaultsConfirm) as String),
                new RestoreDefaultsConfirmationDelegate(self),
                WatchUi.SLIDE_IMMEDIATE);
        } else if (id instanceof Number) {
            var setting = id as SettingsValues.Setting;
            WatchUi.pushView(
                new ThresholdPicker(setting, WatchUi.loadResource(LABELS[setting]) as String),
                new ThresholdPickerDelegate(self, setting),
                WatchUi.SLIDE_LEFT);
        }
    }

    // Writes one threshold and applies it.
    function write(setting as SettingsValues.Setting, value as Number) as Void {
        Properties.setValue(SettingsValues.key(setting), value);
        SettingsMenu.apply();
        refresh();
    }

    // Resets the four thresholds; Run Alerts is left alone.
    function restoreDefaults() as Void {
        for (var i = 0; i < SettingsValues.SETTINGS.size(); i++) {
            var setting = SettingsValues.SETTINGS[i];
            Properties.setValue(SettingsValues.key(setting), SettingsValues.defaultValue(setting));
        }
        SettingsMenu.apply();
        refresh();
    }

    private function refresh() as Void {
        for (var i = 0; i < _items.size(); i++) {
            _items[i].setSubLabel(sublabel(SettingsValues.SETTINGS[i]));
        }
        WatchUi.requestUpdate();
    }

    private function sublabel(setting as SettingsValues.Setting) as String {
        return SettingsValues.valueText(setting, SettingsMenu.storedValue(setting));
    }
}

// "Climb rate (m/h)" over the bare values (with the unit too, "1500 m/h" is
// clipped beside OK on fenix7), opening on the stored value.
class ThresholdPicker extends WatchUi.Picker {

    function initialize(setting as SettingsValues.Setting, label as String) {
        Picker.initialize({
            :title => new PickerText(label + " (" + SettingsValues.unit(setting) + ")", Graphics.FONT_TINY,
                WatchUi.LAYOUT_VALIGN_BOTTOM),
            :pattern => [new ThresholdPickerFactory(setting)],
            :defaults => [SettingsValues.startIndex(setting, SettingsMenu.storedValue(setting))],
            :confirm => new PickerText(WatchUi.loadResource(Rez.Strings.Ok) as String, Graphics.FONT_TINY,
                WatchUi.LAYOUT_VALIGN_CENTER)
        });
    }
}

// White text that paints its own black background. The fenix7 simulator draws the
// native picker's body white, which hides white text (Garmin's own OK included)
// and there's no option to theme it; painting each cell keeps the text readable
// whichever background a device uses.
class PickerText extends WatchUi.Text {

    function initialize(text as String, font as Graphics.FontType, locY as Numeric) {
        Text.initialize({
            :text => text,
            :color => Graphics.COLOR_WHITE,
            :font => font,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => locY
        });
    }

    function draw(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Text.draw(dc);
    }
}

// A thin wrapper over SettingsValues' value list.
class ThresholdPickerFactory extends WatchUi.PickerFactory {

    private var _setting as SettingsValues.Setting;

    function initialize(setting as SettingsValues.Setting) {
        PickerFactory.initialize();
        _setting = setting;
    }

    function getSize() as Number {
        return SettingsValues.count(_setting);
    }

    function getValue(index as Number) as Object? {
        return SettingsValues.valueAt(_setting, index);
    }

    function getDrawable(index as Number, isSelected as Boolean) as WatchUi.Drawable? {
        return new PickerText(SettingsValues.valueAt(_setting, index).toString(), Graphics.FONT_MEDIUM,
            WatchUi.LAYOUT_VALIGN_CENTER);
    }
}

// Confirming writes the picked value; BACK writes nothing, so an off-step value
// set on the phone survives a look.
class ThresholdPickerDelegate extends WatchUi.PickerDelegate {

    private var _menu as UpliftMenuDelegate;
    private var _setting as SettingsValues.Setting;

    function initialize(menu as UpliftMenuDelegate, setting as SettingsValues.Setting) {
        PickerDelegate.initialize();
        _menu = menu;
        _setting = setting;
    }

    function onAccept(values as Array) as Boolean {
        _menu.write(_setting, values[0] as Number);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

class RestoreDefaultsConfirmationDelegate extends WatchUi.ConfirmationDelegate {

    private var _menu as UpliftMenuDelegate;

    function initialize(menu as UpliftMenuDelegate) {
        ConfirmationDelegate.initialize();
        _menu = menu;
    }

    // "No" returns to the menu unchanged.
    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _menu.restoreDefaults();
        }
        return true;
    }
}
