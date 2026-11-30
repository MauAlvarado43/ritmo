# Ritmo · Fitness Local-First

Personal app for the Galaxy S24 Ultra, with a training companion for the Galaxy Watch 6. Flutter, Riverpod, GoRouter, Drift/SQLite and a Kotlin bridge; Wear OS with Compose, Room and Health Services. No backend, account, telemetry or commercial AI API.

The app's UI is in Spanish; screen and button names below are quoted as they appear in the app.

## What you can log

- **Routines:** reusable plans with several groups, exercises, planned sets/reps and starting load in lb. Tap the card to see the detail and play to start. Reorder with the handle or by moving up/down; UUIDs and values are preserved. Dividers follow that order, even when groups alternate. Pick any exercise and confirm its sets from a counter with suggested loads. Targets never inflate the history.
- **Per day:** sessions with a focus and exercises grouped by muscle; history and calendar with past dates.
- **Several groups per session:** select Chest + Back + Shoulders, or any other combination, and add exercises from each group. Sets are counted under each exercise's group.
- **Profile and settings:** name, goal, height and optional targets for weekly sessions, kcal and sleep. Suggested focus and default chart period are stored in SQLite.
- **Weight and waist:** dated entries, editing, history and charts; kg and cm. Weight imported from Samsung keeps its origin.
- **Sleep:** automatic import on open/resume, with permissions already granted. Timeline and REM, deep, light and awake times, hours slept, awakenings and trends. Missing stages are shown as unavailable; older local entries remain editable.
- **Strength:** performed reps and load in **lb**, last real value as a suggestion, a catalog of your exercises and set correction. Older kg entries are kept and shown converted.
- **Time:** session stopwatch with play/pause and persistence. Discarding an accidental session releases the active record without deleting its local journal.
- **Running:** manual time/distance entry or play/pause with phone GPS, a recording notification, checkpoints and paused recovery after process death. GPS distance is approximate; no cloud maps.
- **Meals:** name, foods/portions, type and kcal per date; reusable/editable menus. Planned meals are distinguished from eaten ones and don't inflate the total.
- **Progress:** interactive charts of sets, km and kcal per day, max load per exercise, sets per muscle group and daily average of recorded heart rate; 7/30/90-day periods. Missing nutrition data is not treated as zero intake, and simulated heart rate is excluded from statistics.
- **Water:** quick 250/500 ml glasses, editable amount and time, per-date entries, history and chart.
- **Reminders:** Ajustes → Recordatorios; local daily notifications for meals, water, training and weigh-ins, each with its own time and toggle. Includes a test notification; tapping the notification opens today's log.
- **Deleting records:** trash buttons with confirmation in the workout detail, history, calendar and manual entries. Deleting a session or run updates statistics and keeps reusable templates.
- **Foods and menus:** local bank of portions, kcal and optional macros; reusable menus that copy their values into each meal. Editable meal time and snapshots that preserve the past.
- **Watch without the phone at the gym:** routines stored in Room, workout/run stopwatch, real sets with defaults and automatic ACK.
- **BMI and units:** computed from dated weight and profile height; loads in lb with their kg equivalent.
- **Heart rate during activity:** the Wear OS APK measures through Health Services and stores in Room; the phone receives samples over the Data Layer with UUIDs, integrity checks, deduplication and an ACK after commit. Each session/run keeps its measurement intervals, chart and mean/max of real readings. The watch session starts and stops the sensor according to available permissions and capabilities.

- **Samsung Health:** import by period/categories through Health Connect, with optional history permission. Shared steps, distance, sessions, weight, heart rate, sleep and nutrition keep their origin and have their own charts/history. [Setup and limits](docs/samsung-health.md).

Own visual identity: dark purple theme, lavender/pink and a vector «Ritmo» icon. Four destinations: Inicio (summary), Entrenar (routines/running), Progreso (charts/calendar) and Tú (profile/settings). Training separates choosing, the set and rest, moves completed exercises to the bottom and returns to Inicio when finished. No fake data is preloaded. [Approved design and implementation](docs/approved-interface.md).

## Setup, run and build

The [bin/ scripts](bin/README.md) locate the tools and serialize Flutter commands to avoid conflicts in generated Android files:

```sh
bin/setup.sh
bin/check.sh
bin/emulator.sh
bin/run.sh emulator-5554
```

The first time, if the virtual device is missing, use `bin/emulator-setup.sh`. For the phone, use the ID from `adb devices -l`.

```sh
bin/build.sh
bin/build-watch.sh
bin/integration-test.sh emulator-5554
```

Builds are **release by default**. Phone APK: `dist/ritmo-phone-release.apk`. Watch APK: `dist/ritmo-watch-release.apk`. Both use the local development key: suitable for this personal delivery; keep the key so you can update without uninstalling. To debug, pass `debug` to the corresponding script. [Install on the S24 Ultra](docs/run-on-galaxy.md) · [Install/measure on the Watch 6](docs/watch-pulse.md).

`pubspec.lock`, Drift generated code and the Room schema are committed. SQLite 9 uses private storage excluded from automatic Android backups. Do not uninstall/clear data: export/restore belongs to a later increment.

## Architecture and scope

[Local-first decision](docs/architecture.md) · [Code organization](docs/code-structure.md) · [Profile, measurements, sleep and navigation](docs/personal-area.md) · [Increment 2](docs/increment-2.md) · [Planned general sync](docs/sync-protocol.md) · [Planned AI and backups](docs/backup-and-ai.md) · [Testing](docs/testing.md) · [Verification](docs/verification.md).

The phone is the main source of truth. The watch stores its own routines and sessions in Room, with a stopwatch, free exercise choice and reps/load logging. It sends sessions and heart rate automatically; the phone imports when Ritmo is opened or kept open. You can hand off control of an active session: the device waits for confirmation before recording, preserving UUIDs, sets and time. [Contracts, conflicts and limits](docs/watch-training.md). Health Connect and Samsung must be verified on the real phone. Importing Samsung downloads, AIContextExporter and full JSON/encrypted backups remain for later increments.

```text
lib/
  app.dart              # MaterialApp bootstrap
  app/                  # routes and theme
  application/          # shared selected day
  data/                 # connection, per-area tables and SQLite migrations 1–8 → 9
  domain/               # models, dates, units, validation and contracts
  features/
    home/               # daily summary and shortcuts
    settings/           # profile, targets and local preferences
    reminders/          # daily schedules and local Android scheduling
    body/               # weight and waist by date
    sleep/              # real stages and authorized automatic import
    routines/           # exercise templates, targets and loads
    hydration/          # water by date, time and history
    workouts/           # training, quick logging, sets and stopwatch
    running/            # manual runs, GPS and recovery
    nutrition/          # journal, food bank, macros and menus
    wear/               # catalog, validation and reception of watch sessions
    pulse/              # Watch heart-rate import and status
    statistics/         # aggregates and charts of own records
    health/             # Health Connect, Samsung history and charts
    calendar/           # journal calendar
  platform/             # Android adapters: storage, GPS, health and watch
  ui/                   # shared components, palette, brand, charts and errors
android/wear/           # Compose / Room / Health Services companion
assets/branding/        # original icon SVG
bin/                    # executable scripts
dist/                   # ready-to-install APKs (generated, outside Git)
test/                   # SQLite, migrations, calculations and UI
integration_test/       # real Android flow on a temporary database
```

Modules with persistence separate `data/`, `application/` and `presentation/`. Forms and cards live in `presentation/widgets/`; screens connect state to those components. SQLite 9 keeps previous records and adds the nullable time of measurements. Room keeps its schema 2 and extends the versioned transport envelopes. [Flows and details](docs/routines-and-daily-records.md) · [Reminders](docs/local-reminders.md).
