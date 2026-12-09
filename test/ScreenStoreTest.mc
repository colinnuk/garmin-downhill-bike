import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

// These go through the real Application.Storage, so each puts back what was
// stored before it ran.
(:test)
module ScreenStoreFixture {

    function stored() as Application.Storage.ValueType {
        return Application.Storage.getValue(ScreenConfig.STORAGE_KEY);
    }

    function restore(previous as Application.Storage.ValueType) as Void {
        if (previous == null) {
            Application.Storage.deleteValue(ScreenConfig.STORAGE_KEY);
        } else {
            Application.Storage.setValue(ScreenConfig.STORAGE_KEY, previous);
        }
    }
}

(:test)
function nothingStoredLoadsTheDefaultScreens(logger as Logger) as Boolean {
    var previous = ScreenStoreFixture.stored();
    Application.Storage.deleteValue(ScreenConfig.STORAGE_KEY);
    var loaded = ScreenStore.load();
    ScreenStoreFixture.restore(previous);

    var expected = ScreenConfig.defaults(MapScreen.isAvailable());
    Test.assertEqual(loaded.size(), expected.size());
    Test.assertEqual(ScreenConfigFixture.names(loaded), "Current Run|Session|HR & Sensors");
    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(loaded), ScreenConfigFixture.types(expected));
    return true;
}

(:test)
function aSavedScreenListChangesWhatLoads(logger as Logger) as Boolean {
    var list = [
        ScreenConfig.screenOf(ScreenConfig.RUNS),
        ScreenConfig.dataScreen("Screen 1", ScreenConfig.HEADER_NONE, 1, [DataFields.RUN_MAX_SPEED] as Array<Number>)
    ] as Array<ScreenConfig.Screen>;
    var previous = ScreenStoreFixture.stored();
    ScreenStore.save(list);
    var loaded = ScreenStore.load();
    ScreenStoreFixture.restore(previous);

    ScreenConfigFixture.assertArray(ScreenConfigFixture.types(loaded), [ScreenConfig.RUNS, ScreenConfig.DATA]);
    ScreenConfigFixture.assertScreen(loaded[1], "Screen 1", ScreenConfig.HEADER_NONE, 1, [DataFields.RUN_MAX_SPEED]);
    return true;
}

(:test)
function corruptStorageLoadsTheDefaultScreens(logger as Logger) as Boolean {
    var previous = ScreenStoreFixture.stored();
    Application.Storage.setValue(ScreenConfig.STORAGE_KEY, {"version" => 1, "screens" => "lots"});
    var loaded = ScreenStore.load();
    ScreenStoreFixture.restore(previous);

    Test.assertEqual(ScreenConfigFixture.names(loaded), "Current Run|Session|HR & Sensors");
    return true;
}
