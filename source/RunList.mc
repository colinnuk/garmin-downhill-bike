import Toybox.Lang;

// Picks which finished runs a list shows.
module RunList {

    // The latest maxCount runs, newest first, from runs held oldest first.
    // A null maxCount takes every run.
    function latest(runs as Array<RunStats>, maxCount as Number?) as Array<RunStats> {
        var count = runs.size();
        if (maxCount != null && maxCount < count) {
            count = maxCount;
        }
        var latest = [] as Array<RunStats>;
        for (var i = runs.size() - 1; latest.size() < count; i--) {
            latest.add(runs[i]);
        }
        return latest;
    }
}
