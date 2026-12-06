import Toybox.Lang;
import Toybox.Test;

(:test)
module RunListFixture {

    // Runs numbered 1 to count, oldest first, as the detector holds them.
    function runsNumberedUpTo(count as Number) as Array<RunStats> {
        var runs = [] as Array<RunStats>;
        for (var i = 1; i <= count; i++) {
            runs.add(new RunStats(i));
        }
        return runs;
    }

    function numbers(runs as Array<RunStats>) as String {
        var result = [] as Array<Number>;
        for (var i = 0; i < runs.size(); i++) {
            result.add(runs[i].number);
        }
        return result.toString();
    }
}

(:test)
function noRunsGivesAnEmptyList(logger as Logger) as Boolean {
    Test.assertEqual(RunList.latest(RunListFixture.runsNumberedUpTo(0), 4).size(), 0);
    Test.assertEqual(RunList.latest(RunListFixture.runsNumberedUpTo(0), null).size(), 0);
    return true;
}

(:test)
function fewerRunsThanFitAreAllListedNewestFirst(logger as Logger) as Boolean {
    var runs = RunList.latest(RunListFixture.runsNumberedUpTo(3), 4);
    Test.assertEqual(RunListFixture.numbers(runs), "[3, 2, 1]");
    return true;
}

(:test)
function moreRunsThanFitListTheLatestNewestFirst(logger as Logger) as Boolean {
    var runs = RunList.latest(RunListFixture.runsNumberedUpTo(7), 4);
    Test.assertEqual(RunListFixture.numbers(runs), "[7, 6, 5, 4]");
    return true;
}

(:test)
function noCapListsEveryRunNewestFirst(logger as Logger) as Boolean {
    var runs = RunList.latest(RunListFixture.runsNumberedUpTo(7), null);
    Test.assertEqual(RunListFixture.numbers(runs), "[7, 6, 5, 4, 3, 2, 1]");
    return true;
}
