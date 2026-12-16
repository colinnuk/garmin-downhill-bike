# garmin-downhill-bike

**Downhill MTB**: a Connect IQ watch activity for downhill mountain biking. It records rides like the native Mountain Bike app, but detects uplift (lifts, gondolas, shuttles) the way the Ski app does and leaves it out.

Target devices: Fenix 7 family, Fenix 8 (including Pro and Fenix E), Epix 2 / Epix 2 Pro, Enduro 3, Forerunner 965 and Edge 540. Only the Fenix 7 has had its screens checked in the simulator (see [Devices](#devices)).

## Devices

`manifest.xml` lists every device that passes the strict build (`-l 3`) with Connect IQ SDK 9.3.0. Passing the build means the app compiles and type-checks against that device's profile. It does **not** mean its screens have been looked at: apart from `fenix7`, none of the listed devices has been checked in the simulator.

| Family | Profile IDs in the manifest |
| --- | --- |
| Fenix 7 family | `fenix7` (screens checked in the simulator), `fenix7s`, `fenix7x`, `fenix7pro`, `fenix7spro`, `fenix7xpro`, `fenix7pronowifi`, `fenix7xpronowifi` |
| Fenix 8 / Fenix 8 Pro / Fenix E | `fenix843mm`, `fenix847mm`, `fenix8solar47mm`, `fenix8solar51mm`, `fenix8pro47mm`, `fenixe` |
| Epix 2 / Epix 2 Pro (AMOLED) | `epix2`, `epix2pro42mm`, `epix2pro47mm`, `epix2pro51mm` |
| Enduro 3 | `enduro3` |
| Forerunner 965 | `fr965` |
| Edge 540 | `edge540` |

**Edge 540 is untested.** It's a bike computer, not a watch: a rectangular screen with UP/DOWN button navigation and a different button layout. The app compiles for it, but it may look or behave wrong there.

The build warns that the 40×40 launcher icon is scaled to fit the larger or smaller launcher size on the Epix 2, Fenix 8, Fenix E, Forerunner 965 and Edge 540. The icon still works; it may just look soft.

Every screen lays itself out from the screen's width, height and shape (`source/ScreenLayout.mc`, `source/ScreenRows.mc`): each row is measured with the device's own fonts, stepping down to smaller fonts until the whole stack fits inside the round bezel, the semi-octagon outline, or clear of an Instinct-style sub-screen. Unit tests cover the fitting on 176 px, 260 px and 454 px round screens and a 176 px semi-octagon, but the real fonts of the devices above (other than `fenix7`) have not been checked.

Not in the manifest:

| Family | Profile IDs | Reason |
| --- | --- | --- |
| Enduro 2 | `enduro2` | No device profile in SDK 9.3.0's device set used for the build. |
| Fenix 8 Pro (other sizes) | — | Only `fenix8pro47mm` has a profile. |
| Fenix 9 / Fenix 9 Pro | `fenix943mm`, `fenix947mm`, `fenix9pro43mm`, `fenix9pro47mm`, `fenix9pro51mm`, `fenix9prosolar47mm`, `fenix9prosolar51mm` | Profiles exist but not added yet: not in the first device list. Add them like any other device. |
| Enduro 4 | `enduro4` | Profile exists but not added yet: not in the first device list. |
| Fenix 6 | `fenix6`, `fenix6s`, `fenix6pro`, `fenix6spro`, `fenix6xpro` | Not targeted. |
| Forerunner | `fr255`, `fr255s`, `fr255m`, `fr255sm`, `fr265`, `fr265s`, `fr955` | Not targeted. |
| Instinct 2 / 3 (semi-octagon, sub-screen) | `instinct2`, `instinct2s`, `instinct2x`, `instinct3amoled45mm`, `instinct3amoled50mm`, `instinct3solar45mm` | Not targeted. |

Profile IDs are the SDK Manager's names; check them there, as the list changes with new models. Devices to leave out even if they build: any without a barometric altimeter (uplift detection needs it; check each Instinct variant's spec), and any whose API level is below the manifest's `minApiLevel` (3.2.0). A device that fails the strict build is left out and listed above with the reason. The app code isn't changed to make it build.

To add a device:

1. Download its profile in the SDK Manager (**Devices** tab).
2. `.\build.ps1 build -Device <id>`: must build cleanly.
3. Add `<iq:product id="<id>"/>` to `manifest.xml` and remove it from the table above.
4. Recommended: `.\build.ps1 run -Device <id>` and check GPS-wait, Current Run, Session, HR & Sensors, Runs, Map (where the watch has one), the run-end popup (BACK while recording), the menu (START), Settings (hold UP on GPS-wait, or START → Settings) with Data Screens (the list, a data screen's editor, the Layout, Header and field lists, Add Screen, and the Remove and Restore defaults confirmations), Uplift Detection, each threshold picker and the Restore defaults confirmation, and the summary (Save) and its Runs list (START, then Runs) for clipped text. Once checked, mark it in the table above as you would `fenix7`.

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
- While recording, UP/DOWN cycle the rider's list of data screens, wrapping round, and recording opens on the first one. The list is kept on the watch only (`Application.Storage` key `screens`, never shown on the phone); with nothing stored, or if what's stored can't be read, it is the default: **Current Run** (state badge, speed, run time, run vertical drop), **Session** (runs, total descent, max speed, ride time), **HR & Sensors** (clock, HR and HR zone, power, cadence), **Runs** and **Map**. Current Run, Session and HR & Sensors are all the same generic data screen (`source/DataScreenView.mc`): a header over a layout of 1 to 4 fields from the field catalogue (`source/DataFields.mc`). Fields without a sensor reading show `--`. Feed HR, power and cadence from **Simulation → Activity Data** (or **Simulation → Sensors**); they're recorded into the FIT along with GPS.
- The **Runs** screen lists finished runs, newest first, as `#7  3:42  1.24 km` (run number, run time, distance in the watch's distance units). It shows as many as fit the screen, with no scrolling, and "No runs yet" until the first run finishes. The run in progress isn't listed; it's on Current Run.
- The **Map** screen is the watch's native map, centred on the rider with the session's track. It appears only on watches with the native map view (Connect IQ `MapTrackView`); elsewhere the cycle skips it. Watches without topo maps (such as the base Fenix 7) show the track on a blank background. It is view-only: UP/DOWN and BACK work as on the other data screens.
- While recording, the app pauses the activity timer on uplift and resumes it with a new lap when the next run starts, so each run is one lap. The Current Run screen shows a **RUN** (green) or **UPLIFT** (orange) badge. To try it, play back `sim/lift-session.gpx` (three runs separated by a chairlift and a gondola, with a wait at the top) from **Simulation → Activity Data**. Expect the badge to turn UPLIFT about 15 s into each lift and back to RUN on the descent after the stop at the top, the timer to stand still on the lifts, and the saved FIT to have three laps.
- A run only starts after the rider has got off the lift: once climbing stops, speed has to drop below the resume speed (smoothed over 8 s), as when stepping out of a shuttle or rolling off a chair. Riding off (descending, or level at or above the resume speed) after that starts the run. Until then the rider stays on uplift, so a shuttle driving along a level or downhill road doesn't start a run, and neither does BACK-to-UPLIFT while still rolling. Slowing down and then climbing again (a van at a junction) doesn't count. Press BACK to start a run by hand if you rode straight off without slowing.
- Near the uplift thresholds (within ±20% of the climb rate or speed threshold), HR decides: above 70% of max HR the climb counts as human-powered and stays in the run; at or below it counts as uplift. Max HR is the top of zone 5 in the user profile's cycling HR zones (or the default zones). Without HR or max HR, the thresholds alone decide.
- Detection thresholds are app settings: uplift climb rate (m/h, default 1500), uplift speed while climbing (km/h, default 15), uplift hold time (s, default 15) and resume speed (km/h, default 6). Edit them on the watch in **Settings → Uplift Detection** (see below), in the simulator with **File → Edit Application Settings**, or, for Store installs, in the Connect IQ / Garmin Connect app. Watch and phone edit the same settings, so whichever changed last wins. Changes apply immediately, even mid-recording, without resetting the current state. Out-of-range values are clamped to the ranges in `source/DetectorSettings.mc`.
- **Settings on the watch** (the only way to change settings on a sideloaded app, since Garmin Connect shows settings only for Store installs): hold UP (MENU) on the GPS-wait screen, or press START while recording and choose **Settings** after Discard (BACK returns to that menu). **Uplift Detection** lists the four thresholds with their current values; selecting one opens a picker on the current value (climb rate in 100 m/h steps, uplift speed and resume speed in 1 km/h, hold time in 5 s), over the same ranges as the phone settings. An off-step value set on the phone opens on the nearest step (ties go up) but is only replaced if you confirm; BACK leaves it as it was. **Restore defaults** asks first, then resets the four thresholds to 1500 m/h, 15 km/h, 15 s and 6 km/h, leaving Run Alerts alone. **Run Alerts** is an on/off toggle. Values stay metric, as in the phone settings.
- **Settings → Data Screens** edits the screen list on the watch. It lists the screens in cycle order (data screens with their field count, e.g. "3 fields"), then **Add Screen** and **Restore defaults**. Selecting a data screen opens its editor: **Layout** (1 to 4 fields; the first fields are kept and new slots get sensible defaults), **Header** (None, State badge, Clock or Title, where Title shows the screen's name), **Field 1…N** (any field from the catalogue, the same field may appear twice), then **Move Up**, **Move Down** and **Remove** (asks first). Runs and Map offer only Move Up / Move Down / Remove. Actions that can't apply are hidden: Move Up on the first screen, Move Down on the last, Remove when only one screen is left. **Add Screen** offers a new data screen ("Screen N", Clock header, speed / run time / run drop), plus Runs or Map if they were removed (Map only on watches with maps); it disappears at 8 screens. **Restore defaults** asks first, then puts back the five default screens. Every change is saved at once and kept across restarts. Edited while recording, the changes show when you Resume, on the same screen position (or the last screen if yours was removed).
- BACK (the lap key) while recording toggles RUN/UPLIFT by hand, with the same effect as detection: it pauses the timer, or resumes it with a new lap. Detection carries on from the new state. While recording, BACK never exits the app or adds a separate lap.
- Run alerts: when a run ends (detected or by BACK) the watch vibrates twice and shows a popup with the run number, run time, vertical drop and max speed. Any button or touch closes it (the press does nothing else) and it closes by itself after 8 s. A new run gets one short vibration. Vibration follows the watch's own vibration setting. The **Run alerts** app setting (default on; **Settings → Run Alerts** on the watch) turns both off, and changes apply immediately.
- START on the GPS-wait screen starts recording a Cycling / Downhill activity. START while recording opens Resume / Save / Discard / Settings. Save shows a session summary. BACK on it exits the app. START on it opens **Runs / Exit**: Runs (shown once at least one run has finished) lists every finished run of the session, newest first, as `#7  3:42` with the distance (`1.24 km`) below. Selecting a run does nothing. BACK goes from the list to the menu and from the menu to the summary, and Exit quits. A run still in progress at Save isn't listed. The simulator writes saved activities to `%TEMP%\com.garmin.connectiq\GARMIN\Activities\`.
- Run and session stats on the watch count riding only. Vertical drop and total descent add up descending altitude only. Ride time is the sum of the runs. When uplift is confirmed, the hold time before it (from where the climb began) is taken off the finished run's time and max speed, so a lift or shuttle doesn't set them. Speed follows the watch's distance units and elevation its elevation units.

## What's in the `.iq`

The `.iq` is a **7-Zip archive, not a ZIP**; signing doesn't change its format. Windows' built-in `tar` can unpack it:

```powershell
mkdir iq; tar -xf DownhillMtb-vX.Y.Z.iq -C iq
```

(7-Zip opens it too, and recent Windows 11 File Explorer does if you rename it to `.7z`.) Inside:

```text
manifest.xml       # the manifest, listing each part number's .prg and its signature
manifest.sig2      # signature over the manifest
dev_key.pub        # your public key (the private key is never in the .iq)
006-B3906-00/      # one folder per device part number
  DownhillMtb-vX.Y.Z.prg
  debug.xml
  006-B3906-00-settings.json
…
```

Folders are named by Garmin **part number**, not by profile ID, and one device can have several part numbers (usually regional variants), so there are more folders than devices in the manifest. Each Build and Release run's summary table maps them: for example `fenix7` → `006-B3906-00`, `006-B3909-00` and `edge540` → `006-B4061-00`.

The `v0.2.0` `.iq` has 31 part-number folders. The device names come from [Logiqx/garmin-ids](https://github.com/Logiqx/garmin-ids). The profile column is confirmed (✔) only where the SDK profile was checked; the rest are inferred from the names, and `?` marks the least certain. The summary table of the next CI run is the authority.

| Part number | Device | Profile |
| --- | --- | --- |
| `006-B3905-00`, `006-B3908-00` (Asia) | fēnix 7S | `fenix7s` |
| `006-B3906-00`, `006-B3909-00` (Asia) | fēnix 7 | `fenix7` ✔ |
| `006-B3907-00`, `006-B3910-00` (Asia) | fēnix 7X | `fenix7x` |
| `006-B4135-00` | tactix 7 | `fenix7x`? |
| `006-B4374-00` | fēnix 7S Pro | `fenix7spro` |
| `006-B4375-00` | fēnix 7 Pro | `fenix7pro` |
| `006-B4376-00` | fēnix 7X Pro | `fenix7xpro` |
| `006-B4341-00` | Enduro 2 | `fenix7xpro`? |
| `006-B4595-00` | fēnix 7 Pro Solar, no Wi-Fi | `fenix7pronowifi` |
| `006-B4596-00` | fēnix 7X Pro, no Wi-Fi | `fenix7xpronowifi` |
| `006-B4532-00` | fēnix 8 47 mm Solar | `fenix8solar47mm` |
| `006-B4533-00` | fēnix 8 51 mm Solar | `fenix8solar51mm` |
| `006-B4776-00` | tactix 8 51 mm Solar | `fenix8solar51mm`? |
| `006-B4534-00` | fēnix 8 43 mm AMOLED | `fenix843mm` |
| `006-B4536-00` | fēnix 8 47/51 mm AMOLED | `fenix847mm` |
| `006-B4775-00` | tactix 8 47 mm AMOLED | `fenix847mm`? |
| `006-B4631-00` | fēnix 8 Pro | `fenix8pro47mm` |
| `006-B4666-00` | fēnix E | `fenixe` |
| `006-B3943-00`, `006-B3944-00` (Asia) | epix (Gen 2) | `epix2` |
| `006-B4312-00` | epix Pro 42 mm | `epix2pro42mm` |
| `006-B4313-00` | epix Pro 47 mm | `epix2pro47mm` |
| `006-B4314-00` | epix Pro 51 mm | `epix2pro51mm` |
| `006-B4542-00` | tactix 7 AMOLED | `epix2pro51mm`? |
| `006-B4556-00` | D2 Mach 1 Pro | `epix2pro51mm`? |
| `006-B4575-00` | Enduro 3 | `enduro3` |
| `006-B4315-00` | Forerunner 965 | `fr965` |
| `006-B4061-00` | Edge 540 | `edge540` ✔ |

Some profiles cover sibling models on the same hardware, so the `.iq` also reaches tactix 7, tactix 7 AMOLED, tactix 8, D2 Mach 1 Pro and Enduro 2, none of which is named in the manifest.

`build.sh` reads the names and part numbers from each device profile's `compiler.json` in the SDK (`DEVICES_DIR`, by default `$HOME/.Garmin/ConnectIQ/Devices` or `/root/.Garmin/ConnectIQ/Devices`). If a profile can't be found, its row shows `?`; that never fails the build. To look one up on a PC with the SDK:

```powershell
Get-Content "$env:APPDATA\Garmin\ConnectIQ\Devices\fenix7\compiler.json" | ConvertFrom-Json | Select-Object displayName, @{n='parts';e={$_.partNumbers.number}}
```
