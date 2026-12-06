import Toybox.Lang;

// One run: the in-progress run while riding, or a finished one.
class RunStats {
    public var number as Number;
    public var durationMs as Number = 0;
    // Descending altitude only; climbing within the run doesn't reduce it.
    public var verticalDropM as Float = 0.0;
    public var maxSpeedMps as Float = 0.0;
    // From the activity's elapsed distance, trimmed with the duration.
    public var distanceM as Float = 0.0;

    function initialize(number as Number) {
        self.number = number;
    }
}

// Totals for the session so far, including the run in progress.
class SessionStats {
    public var runCount as Number = 0;
    public var totalDescentM as Float = 0.0;
    public var maxSpeedMps as Float = 0.0;
    // The sum of run durations.
    public var rideTimeMs as Number = 0;

    function initialize() {
    }
}
