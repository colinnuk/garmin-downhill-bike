# garmin-downhill-bike

**Downhill MTB**: a Connect IQ watch activity for downhill mountain biking. It records rides like the native Mountain Bike app, but detects uplift (lifts, gondolas, shuttles) the way the Ski app does and leaves it out.

Target device: Fenix 7 (`fenix7`). More devices are added to `manifest.xml` as the build validates them.

## Prerequisites

- Connect IQ SDK 9.3.0 installed through the SDK Manager, with the device profiles you build for (for example `fenix7`).
- Java on `PATH` (the SDK tools need it).
- A Connect IQ developer key (DER format).

`build.ps1` finds the SDK from `CIQ_SDK_HOME`, or else the SDK Manager's current SDK (`%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg`).

## Developer key

The key is never committed. Point the build at it in one of these ways (the first one set wins):

1. `.\build.ps1 build -KeyPath C:\path\to\developer_key`
2. The `GARMIN_DEV_KEY` environment variable:
   ```powershell
   $env:GARMIN_DEV_KEY = 'C:\Users\you\Documents\Garmin Dev Key\developer_key'
   ```
3. A `.dev-key-path` file in the repo root (gitignored) whose first line is the key's path.

`.gitignore` excludes key files (`*.der`, `*.pem`, `developer_key*`), build output (`bin/`, `*.prg`) and local config (`.dev-key-path`).

## Commands

| Command | What it does |
| --- | --- |
| `.\build.ps1 build [-Device fenix7]` | Builds `bin\DownhillMtb-<device>.prg`, signed with your key and strictly type-checked (`-l 3`). |
| `.\build.ps1 test [-Device fenix7]` | Builds the unit-test variant (`monkeyc --unit-test`), starts the simulator if it isn't running, and runs every `(:test)` function. Exits non-zero unless all tests pass. |
| `.\build.ps1 run [-Device fenix7]` | Builds, then launches the app in the simulator. |

Unit tests live in `test/` and are compiled only into the unit-test build.

## Sideloading to a watch

1. Run `.\build.ps1 build`.
2. Connect the watch by USB. It mounts as a drive (on newer firmware it appears as an MTP device named after the watch).
3. Copy `bin\DownhillMtb-fenix7.prg` to `GARMIN\APPS\` on the watch.
4. Disconnect. "Downhill MTB" appears in the watch's activity list.

## Simulator tips

- The GPS-wait screen shows "Acquiring GPS…" until the device reports usable GPS quality, then "GPS ready, press START".
- In the simulator, location events come from **Simulation → Activity Data** playback; set the reported quality with **Settings → Set GPS Quality**.
- BACK on the GPS-wait screen exits the app.
- While recording, UP/DOWN cycle the data screens: **Current Run** (state badge, speed, run time, run vertical drop), **Session** (runs, total descent, max speed, ride time) and **HR & Sensors** (clock, HR and HR zone, power, cadence). Fields without a sensor reading show `--`. Feed HR, power and cadence from **Simulation → Activity Data** (or **Simulation → Sensors**); they're recorded into the FIT along with GPS.
- While recording, the app pauses the activity timer on uplift and resumes it with a new lap when the next run starts, so each run is one lap. The first data screen shows a **RUN** (green) or **UPLIFT** (orange) badge. To try it, play back `sim/lift-session.gpx` (three runs separated by a chairlift and a gondola, with a wait at the top) from **Simulation → Activity Data**. Expect the badge to turn UPLIFT about 15 s into each lift and back to RUN on the descent, the timer to stand still on the lifts, and the saved FIT to have three laps.
- Near the uplift thresholds (within ±20% of the climb rate or speed threshold), HR decides: above 70% of max HR the climb counts as human-powered and stays in the run; at or below it counts as uplift. Max HR is the top of zone 5 in the user profile's cycling HR zones (or the default zones). Without HR or max HR, the thresholds alone decide.
- Detection thresholds are app settings: uplift climb rate (m/h, default 1500), uplift speed while climbing (km/h, default 15), uplift hold time (s, default 15) and resume speed (km/h, default 6). Edit them in the simulator with **File → Edit Application Settings** (on a watch, from the Connect IQ / Garmin Connect app). Changes apply immediately, even mid-recording, without resetting the current state. Out-of-range values are clamped to the ranges in `source/DetectorSettings.mc`.
- BACK (the lap key) while recording toggles RUN/UPLIFT by hand, with the same effect as detection: it pauses the timer, or resumes it with a new lap. Detection carries on from the new state. While recording, BACK never exits the app or adds a separate lap.
- Run alerts: when a run ends (detected or by BACK) the watch vibrates twice and shows a popup with the run number, run time, vertical drop and max speed. Any button or touch closes it (the press does nothing else) and it closes by itself after 8 s. A new run gets one short vibration. Vibration follows the watch's own vibration setting. The **Run alerts** app setting (default on) turns both off, and changes apply immediately.
- START on the GPS-wait screen starts recording a Cycling / Downhill activity. START while recording opens Resume / Save / Discard. Save shows a session summary; START or BACK on it exits the app. The simulator writes saved activities to `%TEMP%\com.garmin.connectiq\GARMIN\Activities\`.
- Run and session stats on the watch count riding only. Vertical drop and total descent add up descending altitude only. Ride time is the sum of the runs. When uplift is confirmed, the hold time before it (from where the climb began) is taken off the finished run's time and max speed, so a lift or shuttle doesn't set them. Speed follows the watch's distance units and elevation its elevation units.
