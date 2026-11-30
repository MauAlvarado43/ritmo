# Ritmo validation

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release --target-platform android-arm64
```

## Automated tests

| File | What it verifies |
| --- | --- |
| `test/weight_test.dart` | exact kg/gram conversion, decimal comma and bounds, rejection of NaN/infinity/negatives |
| `test/activity_test.dart` | lb and defaults per group/exercise, stopwatch, discard, GPS filters, checkpoints, menus/meals, aggregates/charts, idempotent heart rate with integrity, exclusion of simulated/out-of-period samples and v2 → v5 migration |
| `test/daily_widget_test.dart` | meals from forms, chart updates, calendar by date and real reps/lb suggestion in the UI |
| `test/health_test.dart` | 3 → 5 migration, identity, staging/recovery, origin, idempotency, updates/conflicts, partial permissions, repeated pages, sample dates and calculations |
| `test/health_widget_test.dart` | entry from Progreso, import, weight chart and reimport without duplicates |
| `test/workout_repository_test.dart` | session flow, volumes without join duplication, retried UUID, collisions, validation, rollback on journal failure, a single active session, deletion, system clock set back, FK/CHECK and reopening a real SQLite file |
| `test/migration_test.dart` | SQL fixture v1 → v5, preservation of IDs/dates/status/units/identity, snapshots of previous sessions, integrity, structural equivalence with a fresh database and rejection of future versions without reset |
| `test/personal_data_test.dart` | file persistence of profile/measurements/sleep, corrections by date, validation, separate origins, overlapping intervals, multiple groups and 4 → 5 migration |
| `test/personal_widget_test.dart` | real profile and preferences, weigh-in/waist on an earlier date with chart, manual sleep and multi-group selection |
| `test/widget_test.dart` | full UI walkthrough and history detail, resuming an existing capture, 320 × 640 screen with 200% text |
| `integration_test/workout_flow_test.dart` | profile, measurements by date, sleep, multi-group session and SQLite reopen; workout/history on Android with file-backed SQLite and close/reopen; manual run, meal and charts; with `--gps`, play/pause and persistence using the emulator's native positions; Health Connect availability and native permission control |

Repository tests use real native SQLite, not repository mocks. The test that forces a failing trigger proves that a set is not saved if its pending operation fails. Widget tests only replace the database location with in-memory SQLite; they keep the real Riverpod, GoRouter, forms and repository.

Run status and delivery limits are recorded in [verification.md](verification.md). For hardware, see [Galaxy S24 Ultra](run-on-galaxy.md) and [Watch 6](watch-pulse.md). Physical Watch measurement has not been tested in this session, as the user requested. Workout sync and its conflicts/ACKs have local tests. AIContextExporter and full backup remain in their own increments. Health Connect already has local import tests; Samsung/Health Connect with real data remains for the phone.

## Evolving the schema

1. Modify the Drift tables, increment `schemaVersion` and add an explicit path in `MigrationStrategy`.
2. Keep a fixture of each previous version with data that exercises FKs, active/completed sessions and units.
3. Test each path up to the new version without data loss, and compare with a database created from scratch.
4. Regenerate `app_database.g.dart`; review and commit that file and the lockfile.
5. Don't delete SQLite or recreate tables as a substitute for a migration. Reject unsupported future/old versions, without a silent reset.

| New tests | Scope |
| --- | --- |
| `test/effortless_data_test.dart` | routine snapshots and identity; history without planned sets; integer kcal and macros per portion; menu reuse; unknown old times; editable water; heart-rate intervals and late reception; Sleep without requesting permissions; 5 → 7 migration |
| `test/effortless_widget_test.dart` and `test/effortless_flow.dart` | routine creation, second exercise first, quick counter, food bank, portions, reused menu and editable time; the same walkthrough shared with the Android integration |

## Keyboard regression (0.5.1)

`test/form_keyboard_test.dart` opens the exercise, meal and routine forms on a 390 × 844 point screen. It simulates 300/360 point keyboards and verifies usable space, the focused field being visible, buttons above the keyboard and height recovery when it closes. These tests failed with the previous form: the editing area shrank to 28–84 points.

`integration_test/form_keyboard_test.dart` repeats the typing on Android with the system keyboard, including a multi-line description and an exercise name inside a routine. It requires non-zero insets so it can't pass without actually opening the keyboard:

```sh
flutter test integration_test/form_keyboard_test.dart -d emulator-5554 --no-uninstall
```

## Reuse, deletion and reminders (0.6.0)

`test/reuse_delete_data_test.dart` checks independent sessions, active conflicts, replacement of sessions without sets only, idempotent deletions, an intact journal, statistics/last-load filters, late Watch readings and GPS cancellation. The SQLite 6 fixture tests preservation and reopening after migrating to 7.

`test/reuse_delete_widget_test.dart` and `integration_test/reuse_delete_test.dart` share the walkthrough Nuevo entrenamiento → routine → set → finish → reuse → delete active/finished/run, including cancellation and excluding water from Health. They use separate databases and a substituted reminder scheduler in data tests; they don't cancel the system's personal reminders.

`test/reminders_test.dart` and `test/reminders_widget_test.dart` cover valid times, enabling, denied permission, no automatic request, saving, retries and the test reminder. `bin/check-android.sh` runs six Kotlin cases for local time, year change, DST, zone and rescheduling. Interactive native acceptance is described in [local-reminders.md](local-reminders.md).

For the reuse/deletion walkthrough on an emulator:

```sh
flutter test integration_test/reuse_delete_test.dart -d emulator-5554 --no-uninstall
```

The Android suite includes `personal_flow_test.dart`, `workout_flow_test.dart`, `reuse_delete_test.dart` and `form_keyboard_test.dart`. `test_support.dart` waits for the native keyboard to leave a stable geometry and for a button that can receive the tap before saving measurements/sleep. Each suite is installed with `--no-uninstall`.

## Watch training (0.7)

`bin/check-android.sh` includes the Wear stopwatch and set transitions. `bin/test-watch.sh emulator-5556` requires an explicit Wear emulator: it checks Room and seeds a sample routine there. It never runs against a personal watch. `test/wear_contract_test.dart` imports a real Kotlin session from the emulator into a test SQLite database; `test/wear_coordinator_test.dart` checks reconnection and lost confirmation without manual buttons. Phone UI tests use a `FakeWatchBridge` to avoid sending their fixtures to a paired watch.

## Approved design 0.8.0

`approved_training_data_test.dart` covers guided states, double save, capped score, idempotent journals, workout/run control handoffs and the SQLite 8 → 9 migration. `sleep_phases_test.dart` checks stages, duplicates, conflicts, gaps, intervals and exclusion of awake time. The UI and integration walkthroughs were updated to the picker/set/rest flow, returning to Inicio, routine editing and Comidas/Menús/Agua.
