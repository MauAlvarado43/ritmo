# Project scripts

Bash executables for Linux. They work from any directory: they locate the project root and Flutter automatically. `flock` and `setsid` from util-linux are required; Flutter commands are serialized because they share generated Android files. Don't run manual Flutter commands in parallel with these scripts. The emulator starts in its own session and stays open after the script ends.

| Command | Action |
| --- | --- |
| `bin/setup.sh` | dependencies + Drift generation |
| `bin/generate.sh` | regenerate Drift after changing the schema |
| `bin/check.sh` | check formatting without modifying files, analyze and run local tests |
| `bin/check-android.sh` | Kotlin tests for reminders and watch sessions |
| `bin/build.sh` / `bin/build.sh release` | ARM64 release APK for the Galaxy S24 Ultra → `dist/ritmo-phone-release.apk` |
| `bin/build.sh debug` | universal debug APK for emulator/phone → `dist/ritmo-phone-debug.apk` |
| `bin/build-watch.sh` / `bin/build-watch.sh release` | Wear OS companion release APK → `dist/ritmo-watch-release.apk` |
| `bin/build-watch.sh debug` | companion debug APK → `dist/ritmo-watch-debug.apk` |
| `bin/icons.sh` | regenerate launcher icons from the original SVG (Python + cairosvg) |
| `bin/run.sh [ID]` | build, install and run with hot reload |
| `bin/integration-test.sh [ID]` | profile, data flows, reuse/deletion, routine detail/play and reordering, groups and forms with the real Android keyboard |
| `bin/doctor.sh` | diagnostics, available devices and AVDs |
| `bin/emulator-setup.sh` | install emulator/image and create the AVD, keeping an existing one |
| `bin/emulator.sh` | start the AVD in a window and wait for boot |
| `bin/emulator.sh --headless` | start without a window for automated tests |
| `bin/emulator-stop.sh [ID]` | close the emulator without erasing data |
| `bin/gps-demo.sh [EMULATOR_ID]` | simulated GPS route to check measurement; emulators only |
| `bin/prototype.sh [PORT]` | interactive HTML preview of the phone and watch at `http://127.0.0.1:4173/` |

All of them accept `--help`. A failure stops the script and returns a non-zero exit code. SQLite and AVD data are never cleaned automatically.

## APKs to install

Both build scripts use **release by default** and collect the APKs in `dist/`:

```sh
bin/build.sh
bin/build-watch.sh
```

```text
dist/
  ritmo-phone-release.apk
  ritmo-watch-release.apk
```

The folder is created automatically and excluded from Git. Each successful build copies and replaces only the APK for the chosen device/mode. Flutter and Gradle keep their working outputs in `build/`. Both releases use the already configured local development key so personal installs can be updated and the Data Layer can connect.

For debugging you can pass `debug` explicitly; those files have different names. `bin/run.sh` still uses debug for hot reload.

## Emulator development

```sh
bin/setup.sh
bin/emulator-setup.sh       # first time only; downloads the Android image
bin/emulator.sh
bin/run.sh emulator-5554
```

`bin/run.sh` keeps the terminal open: `r` hot reloads, `R` hot restarts and `q` quits. Stop that command before running build/check/integration-test, since it holds the project lock.

```sh
bin/integration-test.sh emulator-5554
bin/check.sh
bin/build.sh release
bin/emulator-stop.sh
```

The integration script sets `--no-uninstall`: Flutter doesn't uninstall the app or its SQLite when it finishes. The tests use separate temporary databases and substitute the reminder scheduler to keep your personal configuration; afterwards run `bin/run.sh` to go back to the normal entrypoint.

Without an ID, run/integration-test select the only connected Android device. If there are several, they ask for an explicit ID instead of arbitrarily choosing between phone and emulator.

The default AVD is `fitness_local_api36`, Android API 36 with Google APIs and an architecture compatible with the host. The AVD name is different from the ADB ID `emulator-5554`. The port must be even, between 5554 and 5682. Data is kept between boots; `-wipe-data` is not used. The log is stored in `.local/emulator.log` and the lock in `.local/flutter.lock`, both excluded from version control.

## Paths and options

Normally there's no need to export variables: PATH or `android/local.properties` are used, with a fallback to `/opt/flutter` and `$HOME/Android/Sdk` on this machine. For another installation:

```sh
export FITNESS_FLUTTER=/path/flutter/bin/flutter
export FITNESS_ANDROID_SDK=/path/Android/Sdk
export FITNESS_JAVA_HOME=/path/jdk-17
```

For a different AVD/port, use the same variables when creating, starting and stopping it:

```sh
FITNESS_AVD=fitness_other bin/emulator-setup.sh
FITNESS_AVD=fitness_other FITNESS_EMULATOR_PORT=5556 bin/emulator.sh
bin/run.sh emulator-5556
bin/emulator-stop.sh emulator-5556
```

`FITNESS_SYSTEM_IMAGE` allows a different image compatible with the machine, for example `system-images;android-35;google_apis;x86_64`. Creation uses the generic `medium_phone` profile. Installation downloads SDK packages; it doesn't accept licenses through an automatic `yes`. If SDK Manager asks for a new license, you have to review and accept it to continue.

`FITNESS_AVD_DIRECTORY` allows changing the AVD directory. The scripts set `ANDROID_AVD_HOME` so avdmanager and emulator use the same location, including this machine's XDG directory.

## Emulation scope

The emulator can check UI, Kotlin, SQLite, restarts and the app's offline flow. It doesn't reproduce Samsung One UI nor guarantee the behavior of sensors, battery or integration with a physical Galaxy Watch. Those checks remain in the [S24 Ultra walkthrough](../docs/run-on-galaxy.md). The watch heart-rate companion already builds; the physical test is pending, as described in [the Watch guide](../docs/watch-pulse.md).

References: [Android Emulator from the command line](https://developer.android.com/studio/run/emulator-commandline) and [emulator acceleration](https://developer.android.com/studio/run/emulator-acceleration).

For the GPS integration, grant Ritmo precise location and use `bin/integration-test.sh emulator-5554 --gps`. In another terminal start `bin/gps-demo.sh emulator-5554`; the simulated movement lasts 90 s. The test uses a temporary database and doesn't add runs to your normal database. The command without `--gps` tests strength, meals, manual running and charts without depending on the sensor.
