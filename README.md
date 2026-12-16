# garmin-downhill-bike

**Downhill MTB**: a Connect IQ watch activity for downhill mountain biking. It records rides like the native Mountain Bike app, but detects uplift (lifts, gondolas, shuttles) the way the Ski app does and leaves it out.

Target devices: Fenix 7 family, Fenix 8 (including Pro and Fenix E), Epix 2 / Epix 2 Pro, Enduro 3, Forerunner 965 and Edge 540. Only the Fenix 7 has had its screens checked in the simulator (see [Devices](#devices)).

## Devices

`manifest.xml` lists every device that passes the [CI](#ci) strict build (`-l 3`). Passing the build means the app compiles and type-checks against that device's profile. It does **not** mean its screens have been looked at: apart from `fenix7`, none of the listed devices has been checked in the simulator.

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
| Enduro 2 | `enduro2` | No device profile in the CI image (`ghcr.io/blackshadev/garmin-connectiq-tools:9.3.0`). |
| Fenix 8 Pro (other sizes) | — | Only `fenix8pro47mm` has a profile in the CI image. |
| Fenix 9 / Fenix 9 Pro | `fenix943mm`, `fenix947mm`, `fenix9pro43mm`, `fenix9pro47mm`, `fenix9pro51mm`, `fenix9prosolar47mm`, `fenix9prosolar51mm` | In the CI image but not added yet: not in the first device list. Add them like any other device. |
| Enduro 4 | `enduro4` | In the CI image but not added yet: not in the first device list. |
| Fenix 6 | `fenix6`, `fenix6s`, `fenix6pro`, `fenix6spro`, `fenix6xpro` | Not targeted. |
| Forerunner | `fr255`, `fr255s`, `fr255m`, `fr255sm`, `fr265`, `fr265s`, `fr955` | Not targeted. |
| Instinct 2 / 3 (semi-octagon, sub-screen) | `instinct2`, `instinct2s`, `instinct2x`, `instinct3amoled45mm`, `instinct3amoled50mm`, `instinct3solar45mm` | Not targeted. |

Profile IDs are the SDK Manager's names; check them there (or with `docker run --rm --entrypoint ls ghcr.io/blackshadev/garmin-connectiq-tools:9.3.0 /root/.Garmin/ConnectIQ/Devices` for the CI image), as the list changes with new models. Devices to leave out even if they build: any without a barometric altimeter (uplift detection needs it; check each Instinct variant's spec), and any whose API level is below the manifest's `minApiLevel` (3.2.0). A device that fails the strict build is left out and listed above with the reason. The app code isn't changed to make it build.

To add a device:

1. Add `<iq:product id="<id>"/>` to `manifest.xml` and remove it from the table above.
2. Open a pull request. The CI build must pass, with the device showing ✅ in the run's summary table.
3. Recommended: check its screens in the simulator. Download its profile in the SDK Manager (**Devices** tab), then run `.\build.ps1 run -Device <id>` and check GPS-wait, Current Run, Session, HR & Sensors, Runs, Map (where the watch has one), the run-end popup (BACK while recording), the menu (START), Settings (hold UP on GPS-wait, or START → Settings) with Data Screens (the list, a data screen's editor, the Layout, Header and field lists, Add Screen, and the Remove and Restore defaults confirmations), Uplift Detection, each threshold picker and the Restore defaults confirmation, and the summary (Save) and its Runs list (START, then Runs) for clipped text. Once checked, mark it in the table above as you would `fenix7`.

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

`.gitignore` excludes key files (`*.der`, `*.pem`, `developer_key*`), build output (`bin/`, `out/`, `*.prg`, `*.iq`) and local config (`.dev-key-path`).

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

## CI

The **Build** workflow (`.github/workflows/build.yml`) runs on every pull request, on every push to `main`, and on demand (**Actions → Build → Run workflow**). A newer push to the same branch cancels the run already in progress. It runs on Linux in the `ghcr.io/blackshadev/garmin-connectiq-tools:9.3.0` container (Connect IQ SDK 9.3.0) and:

1. Compiles the app for each device in `manifest.xml` on its own, with the same strict type check as `build.ps1` (`-l 3`). It carries on after a failure, so one run shows every broken device.
2. Adds a pass/fail table for each device to the run's summary page. The run fails if any device fails.
3. If every device passes, exports a signed release package and uploads it as the artifact **`DownhillMtb-<short sha>`** (download it from the bottom of the run's summary page). The artifact contains `DownhillMtb.iq`, ready for the Connect IQ store. Uploading it to the store is still done by hand.

For a pull request, the short SHA is the PR's head commit, but what's built is that commit merged into its base branch (as GitHub always does for PR checks).

The build logic lives in `.github/scripts/build.sh` (POSIX `sh`), which takes the path of a decoded DER key and the output `.iq` path.

### Signing key secret

The build signs with your developer key, stored base64-encoded as the repository secret **`GARMIN_DEV_KEY_B64`**. Without it (for example on a fork or a Dependabot PR) the build job is **skipped**, not failed. In the workflow the key is decoded to the runner's temp folder (outside the workspace, mode 600) and deleted at the end of the job, even if it fails.

To create the secret, base64-encode your DER key:

```bash
base64 -w0 developer_key > key.b64
```

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes('C:\path\to\developer_key')) | Set-Content -NoNewline key.b64
```

Then add the contents of `key.b64` in **Settings → Secrets and variables → Actions → New repository secret**, named `GARMIN_DEV_KEY_B64`, and delete `key.b64`.

### Reproducing a CI build locally

With Docker, from the repo root (bash; the key's folder is mounted read-only):

```bash
docker run --rm --entrypoint sh \
  -v "$PWD:/src" -w /src \
  -v "/path/to/key-folder:/key:ro" \
  ghcr.io/blackshadev/garmin-connectiq-tools:9.3.0 \
  .github/scripts/build.sh /key/developer_key out/DownhillMtb.iq
```

The output (`out/`, gitignored) holds a `.prg` for each device and the `.iq`. The `.iq` is a 7z archive with one compiled `.prg` for each device part number and a signed `manifest.xml`.

## Releasing

The app's version is the `version` attribute of `<iq:application>` in `manifest.xml` (strict `X.Y.Z`, starting at `0.1.0`). Don't edit it by hand: the **Release** workflow (`.github/workflows/release.yml`) bumps it.

1. Go to **Actions → Release → Run workflow**, leave the branch on **`main`** (any other branch fails straight away), pick the bump (**patch** `0.1.0 → 0.1.1`, **minor** `→ 0.2.0` or **major** `→ 1.0.0`) and run it.
2. The workflow works out the next version, fails if the tag `vX.Y.Z` already exists, then runs the same strict build and export as the Build workflow with the bumped manifest.
3. Only if every device builds and the export succeeds does it commit the bumped `manifest.xml` to `main` as `Release vX.Y.Z`, tag it `vX.Y.Z`, push both, and publish a GitHub Release `vX.Y.Z` with auto-generated notes and **`DownhillMtb-vX.Y.Z.iq`** attached.
4. Download the `.iq` from the release page and upload it to the [Connect IQ store](https://apps.garmin.com/developer/) by hand (Garmin has no upload API).

If the build or export fails, nothing is committed, tagged, pushed or released: fix the problem and run it again. If someone pushed to `main` while the release was running, the push is rejected (it never forces) and no release is created: just run it again. Only one release runs at a time; a second one waits for the first. If the push succeeded but creating the GitHub Release failed, the tag already exists, so create the release by hand from that tag with the `.iq` from the run's `release-vX.Y.Z` artifact.

The version bump can be dry-run locally: `sh .github/scripts/bump-version.sh patch manifest.xml` prints the next version (`--write` also rewrites the manifest).

> **Branch protection:** releases push straight to `main` with the workflow's built-in `GITHUB_TOKEN`. That works because `main` has no branch protection. If you add protection to `main`, the push will be rejected; switch the publish job's checkout and push to a personal access token (or a GitHub App token) that's allowed to bypass the rule. Pushes made with `GITHUB_TOKEN` don't trigger the Build workflow, which is fine because the release already ran the same build.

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
