# Run on the Galaxy S24 Ultra

The [`bin/` scripts](../bin/README.md) provide shortcuts to set up, build, test and run. You can use `bin/run.sh <PHONE_ID>` with the S24 Ultra, or create an Android emulator with `bin/emulator-setup.sh` and `bin/emulator.sh`.

## Tools

Project created and verified with Flutter **3.47.5**, Dart **3.13.4**, JDK **17**, Android SDK platform **36**, Build Tools **36.0.0** and NDK **28.2.13676358**. Use the committed `pubspec.lock` to reproduce dependencies. Minimum Android API 28; the app works with the compatible Android version installed on the S24 Ultra.

On this machine Flutter is at `/opt/flutter` and the SDK at `/home/mau/Android/Sdk`. To use the commands in this documentation from zsh:

```sh
export PATH="/opt/flutter/bin:/home/mau/Android/Sdk/platform-tools:$PATH"
flutter doctor -v
```

On another machine, install Flutter and the Android SDK, configure JDK 17 and accept the corresponding SDK licenses if `flutter doctor` asks. `android/local.properties` is local and must not be shared. If a component is missing, install it from Android Studio/SDK Manager. Downloading dependencies and tools during the build requires a connection; logging workouts in the APK does not.

## Connect

1. On the S24 Ultra open Settings → About phone → Software information. Tap «Build number» seven times and enable developer options.
2. Enable «USB debugging» in Developer options, connect over USB and accept this computer's debugging key.
3. Check the connection; if it shows `unauthorized`, authorize it from the phone. Use the real ID shown, not the model name.

```sh
adb devices -l
flutter devices
```

## Run from source

From the project root:

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run -d <PHONE_ID>
```

There's no need to regenerate Drift unless the schema changes: `app_database.g.dart` is committed. Debug mode has the Internet permission Flutter uses for debugging; the app makes no network requests.

## Install the personal APK

Local release build optimized for the phone's ARM64 processor:

```sh
bin/build.sh
adb -s <PHONE_ID> install -r dist/ritmo-phone-release.apk
```

Universal debug APK, when you need debug:

```sh
bin/build.sh debug
adb -s <PHONE_ID> install -r dist/ritmo-phone-debug.apk
```

Application ID: `dev.localfirst.fitness_local_first`. The template also signs the release build with the local development key; that's fine for this personal delivery, not for publishing on the Play Store. Keep the same key to update with `install -r` while preserving SQLite. A different signature causes an install error: don't uninstall to fix it if you need to keep data. The release manifest doesn't request Internet access. SQLite is stored in `noBackupFilesDir` through a Kotlin channel, and the Android rules exclude automatic backup/transfer.

## Acceptance walkthrough on the phone

1. Open Inicio → Entrenar → Ver biblioteca. Create a Torso routine with Press and Remo; set groups, sets, reps and weight in lb. Edit an exercise and confirm its kg equivalent is shown inline. Long-press its handle to change the order, or tap it and choose Subir/Bajar. Save and reopen: order, loads, sets and reps must be preserved. Check the dividers and the Antebrazo group.
2. Tap the card to see the detail without starting. Use the play button to train with the routine. Choose Remo before Press. Adjust as needed and save a set; go back to the picker whenever you want. Targets don't appear as performed. Completed exercises are grouped at the bottom.
3. Pause/resume, close/reopen and check that the session persists. Finish with the coral button and confirm: it returns to Inicio. If you recorded no sets, it offers to close without saving and keeps the routine. Tap activity time to see the detail and available real heart rate.
4. In Progreso, check the charts by type and Calendario. In Inicio → Comida use Comidas/Menús/Agua; create a food and a menu, reuse it and change a meal's time. Editing a menu doesn't alter what was recorded before.
5. Record weight and waist with date and time. The profile only keeps height/goals. Authorize Sleep in Health Connect and open/resume to import new data; check REM/deep/light/awake when the source shares them.
6. Open both paired apps, receive the routine on the Watch and log offline. On reconnect it is imported automatically. Try handing off a session using the continue button on the other device; wait for the confirmation. Deleting records asks for confirmation and doesn't delete their templates.


## Android integration test

```sh
flutter test integration_test/workout_flow_test.dart -d <PHONE_ID> --no-uninstall
```

It uses a separate temporary SQLite file; it doesn't overwrite `fitness.sqlite`. It walks the UI, closes/reopens the connection and rebuilds the providers to resume and finish. This verifies real persistence on Android; being killed by the system and a physical reboot are checked with the manual walkthrough. It doesn't require Health Connect, sensor permissions or a watch.

## Current design

[Approved interface and implementation](approved-interface.md) · [Offline contracts](watch-training.md) · [Test results](verification.md).
