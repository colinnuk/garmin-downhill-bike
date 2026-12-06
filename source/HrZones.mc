import Toybox.Lang;

module HrZones {

    // zones is UserProfile.getHeartRateZones(): [zone 1 floor, then the top
    // of zones 1 to 5]. Below zone 1 is zone 0; above zone 5 stays zone 5.
    // Null when HR or the zones are unknown.
    function zoneFor(hr as Number?, zones as Array<Number>?) as Number? {
        if (hr == null || zones == null || zones.size() < 2) {
            return null;
        }
        if (hr < zones[0]) {
            return 0;
        }
        var top = zones.size() - 1;
        for (var zone = 1; zone < top; zone++) {
            if (hr <= zones[zone]) {
                return zone;
            }
        }
        return top;
    }

    // Max HR is the top of zone 5. Uses the cycling zones, else the default
    // zones; null when neither gives a usable value.
    function maxHr(cyclingZones as Array<Number>?, defaultZones as Array<Number>?) as Number? {
        var fromCycling = topOf(cyclingZones);
        return fromCycling != null ? fromCycling : topOf(defaultZones);
    }

    function topOf(zones as Array<Number>?) as Number? {
        if (zones == null || zones.size() == 0) {
            return null;
        }
        var top = zones[zones.size() - 1];
        return top > 0 ? top : null;
    }
}
