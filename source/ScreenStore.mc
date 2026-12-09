import Toybox.Application;
import Toybox.Lang;

// The rider's screen list in Application.Storage. Watch-only: there's no
// settings.xml entry, so the phone never sees it. All the validation is in
// ScreenConfig.load; this only reads and writes the stored value.
module ScreenStore {

    // The stored list, repaired where it can be; the defaults if nothing's stored.
    function load() as Array<ScreenConfig.Screen> {
        var raw = null;
        try {
            raw = Application.Storage.getValue(ScreenConfig.STORAGE_KEY);
        } catch (e) {
            raw = null;
        }
        return ScreenConfig.load(raw, MapScreen.isAvailable());
    }

    function save(list as Array<ScreenConfig.Screen>) as Void {
        Application.Storage.setValue(ScreenConfig.STORAGE_KEY,
            ScreenConfig.toStorage(list) as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
    }
}
