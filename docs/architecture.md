# Specification: Local-First Fitness App

Status: full MVP design; incremental implementation. The delivery includes [increment 2](increment-2.md), [Samsung import through Health Connect](samsung-health.md) and [profile, measurements, sleep and new navigation](personal-area.md). SQLite is at version 9. [Routines and low-tap logging](routines-and-daily-records.md) details the current increment. The «implemented version 2» sections keep the description of the first increment; current fields and migrations are defined in `lib/data/app_database.dart` and in those documents.

This document replaces the backend dependencies of the previous specification, whose text was not in the workspace.

## Decision and boundaries

Initial personal use on a Samsung Galaxy S24 Ultra and Galaxy Watch 6. The phone is the authority for canonical data; the watch can record sessions and sets while disconnected. The MVP needs no FastAPI, PostgreSQL, Redis, Docker, users, authentication, cloud services or commercial AI APIs. There is no own server and no automatic calls to external assistants.

| Layer | Stack | Responsibility |
| --- | --- | --- |
| Phone | Flutter, Riverpod, GoRouter | UI, navigation and reactive state |
| Phone persistence | Drift + SQLite | main source of truth, queries and migrations |
| Android | Kotlin, Flutter channels | Health Connect, Sharesheet, SAF and Data Layer |
| Watch | Kotlin, Jetpack Compose for Wear OS | record sessions and sets without the phone |
| Watch persistence | Room + SQLite | durable working data, outbox and inbox |
| Watch sensors | Wear OS Health Services | metrics available and authorized on the device |
| Transport | Wear OS Data Layer | carry operations, ACKs and snapshots; never replace SQLite/Room |
| External metrics | Health Connect | import only supported and authorized types |
| AI | local export + Android Sharesheet | prepare and share context chosen by the user |

The initial buildable version implements only the phone's training flow. The Kotlin bridge obtains `Context.noBackupFilesDir` to host SQLite outside automatic Android backups/transfers. Health Connect, Sharesheet and Data Layer will be added when the module that uses them exists.

## Dependencies and data flow

```mermaid
flowchart LR
    UI[Flutter / GoRouter] --> State[Riverpod]
    State --> Repo[WorkoutRepository]
    Repo --> DB[(Drift / phone SQLite)]
    DB --> Export[Future AIContextExporter]
    Export --> Preview[Editable preview]
    Preview --> Share[Kotlin / ACTION_SEND]
    Watch[Compose Wear OS] --> Room[(Watch Room)]
    Room --> Sync[Catalog and snapshots with ACK]
    Sync <--> Layer[Wear OS Data Layer]
    Layer <--> Bridge[Phone Kotlin bridge]
    Bridge --> Repo
    HC[Health Connect] --> Import[Future Kotlin importer]
    Import --> DB
```

Repositories encapsulate transactions; the UI knows nothing about SQL. Summary, backup and sync services will depend on repositories/queries, not on widgets or a screen's lifecycle. Storage errors are shown without claiming success; no change depends on connectivity.

## Implemented schema (version 2)

Timestamps: integers, Unix UTC milliseconds. Also keep the session start offset to document the original local time. UUID v4 for session, recorded exercise, set, operation and device. A reinstall/restore generates a new installation identity; record UUIDs are preserved.

| Table | Main columns / constraints |
| --- | --- |
| `workout_sessions` | `id` PK UUID; `title`; `status` (`in_progress`, `completed`); `started_at_ms`; `started_offset_minutes`; `completed_at_ms` nullable; `created_at_ms`; `updated_at_ms`; `revision` > 0; `origin_device_id` |
| `session_exercises` | `id` PK UUID; `session_id` FK; `name` (name snapshot); `position` >= 0; `created_at_ms`; UNIQUE(session_id, position) |
| `workout_sets` | `id` PK UUID; `exercise_id` FK; `position` >= 0; `repetitions` 1..1000; `weight_grams` 0..2000000; `recorded_at_ms`; UNIQUE(exercise_id, position) |
| `local_metadata` | `key` PK; `value`; installation identity |
| `pending_operations` | `id` PK UUID; `session_id` FK; `base_revision`; `revision`; `created_at_ms`; `payload_json`; `payload_sha256`; UNIQUE(session_id, revision) |

Unique partial index: only one `in_progress` session on the phone. Indexes for history and the FKs. CHECK on status/completion date; FKs enabled on every connection. Loads are stored as integer grams: 22.5 kg = 22500 g. Volume = SUM(repetitions × grams) / 1000 in kg·reps. It doesn't include body weight and doesn't represent physical work or energy expenditure. Names are snapshots so that changing a future catalog doesn't alter history.

Each change increments the session aggregate's revision and writes its snapshot to `pending_operations` inside a single transaction. Deleting a set is represented by the subsequent full revision. This journal is local preparation, not a sync engine. Its records are not purged before ACK and a retention policy are implemented.

Version 1 is defined as the base schema of the first four tables and is kept as a SQL fixture. Migration 1 → 2 adds `pending_operations` and an initial snapshot operation for each existing session, without changing IDs or deleting data. The first delivery creates version 2 directly. The base SQL schema and migration tests are part of the repository; no previous backend was migrated. No destructive migration or automatic downgrade is allowed.

## Future schema, by increment

These tables don't exist yet. They will be added through real migrations when each module is implemented; empty tables are not created to pretend features exist.

| Domain | Planned tables and keys |
| --- | --- |
| Routines | `exercises` (UUID, name, load type, groups); `muscle_groups`; `exercise_muscles` (primary/secondary group); `routines`; `routine_exercises` (order, target sets/reps/load). The session stores a copy of the plan and an optional `routine_id`. |
| Sync | `devices`; `sync_inbox` (operation_id PK, hash, durable result); `sync_outbox` (operation, attempts, next_attempt); `sync_conflicts` (candidates, base revision, resolution); `sync_transfers` and `sync_chunks` (transfer_id, sequence, hash); `canonical_changes` (monotonic phone cursor); tombstones/cancellation. Migrate `pending_operations` to the outbox without changing operation_id. |
| Profile / goals | `profile`; `goals` (type, unit, period, target, validity); all goal values kept separate from observed records. |
| Weight / measurements | `body_measurements` (type, canonical unit, scaled value, measured_at, source). |
| Nutrition | `food_entries` and `food_macros` (kcal, protein/carbs/fat in scaled integer units, provenance and whether they are estimates). Manual entry in the MVP; no mandatory food API. |
| Recovery | `recovery_entries` (subjective sleep, soreness/fatigue, documented scale); imported metrics in the health table. |
| Health | `health_records` (type, source_package, external_id, source_modified_at, interval, unit, value); UNIQUE(source_package, type, external_id); `health_import_cursors` and child samples for heart rate. |

Syncable records will include UUID, revision, created/updated/deleted timestamps, source/origin and provenance. Synced deletions will be tombstones; an entity still referenced by unacknowledged operations will not be deleted. Load and unit must be compatible with the exercise: future modalities should separate external load, assistance and body weight. Don't compare loads across different exercises.

## Phone offline flow, implemented

1. Start: validate the title, generate a UUID, save session and operation in SQLite. Navigation to logging happens after the commit.
2. Add exercise: persist a snapshot with UUID and order inside a transaction.
3. Add/delete set: validate reps/load, update the aggregate and write the operation atomically. The UI observes Drift streams; it only shows data confirmed by SQLite.
4. Close/kill the process: only the form text not yet submitted is lost. Confirmed session, exercises and sets survive. «Continuar entrenamiento» appears on the home screen.
5. Finish: reject sessions without sets, set status `completed`, set the timestamp and write the operation. The same session appears in history; finishing again returns the session without a second operation.
6. Reopen: list and detail are rebuilt from SQLite. No remote request and no account needed.

Preferences and widget state are not used as set storage. Ordering doesn't depend only on timestamps: positions and UUIDs break ties. In local operations `updated_at_ms` never goes backwards even if the system clock changes; `revision` determines order, not the clock.

## Watch and sync

Room records first and creates the operation in the same transaction. The watch keeps pending sessions and sets while disconnected. Health Services is an optional metrics source; manual set logging doesn't depend on sensors or health permissions. Query capabilities at runtime; don't promise measurements the Galaxy Watch 6 lacks.

The phone accepts idempotent operations, generates canonical revisions and acknowledges only after the commit. Concurrent divergence produces an explicit conflict; timestamp-based last-write-wins is not used. See [contract and recovery](sync-protocol.md).

## Health Connect

Implemented: manual, paginated import by period/categories, Samsung Health only, with staging/transaction, stable UUIDs, idempotent updates, explicit conflicts, optional history permission, history and charts. See [scope and limits](samsung-health.md). Deletions at the source keep local copies; background reads are not requested. The following paragraphs describe the planned evolution towards automatic reconciliation with change cursors.

The Kotlin bridge checks availability and requests permissions only for the selected types. Paginated import of intervals, transactional persistence and a change cursor; reimporting doesn't duplicate records. Process source updates and deletions; if a cursor expires, run a paginated reconciliation. Store provenance to avoid double-counting manual sessions and equivalent imported records. Permissions for history or background reads are requested separately and only when a feature actually needs them. Denied permissions don't block workouts.

Having Samsung Health doesn't guarantee that every watch metric reaches Health Connect. Show only compatible available data and its origin. The first APK didn't have those permissions; Ritmo 0.3.0 declares read access to the seven implemented categories and optional history.

## AI, privacy and backup

See [AI and backup contracts and flows](backup-and-ai.md). AIContextExporter computes over SQLite records, exports JSON/Markdown and allows reviewing/editing before sharing. Android Sharesheet offers compatible targets; the user chooses. No URLs are assumed for prefilling ChatGPT/Claude, no unauthorized OAuth and no availability of a receiving app. No OpenAI/Anthropic APIs in the MVP.

SQLite lives in private storage; the MVP has no telemetry and no network. Android auto-backup is disabled: nothing is silently delegated to a cloud. Explicit backups through the Storage Access Framework; optional encryption and a user-chosen location in a future stage. SHA-256 detects corruption; it is not encryption nor proof of authenticity.

## MVP sequence and exit criteria

1. **Current delivery:** record session/exercises/sets/loads, offline persistence, recovery and history. Buildable Flutter, migration and tests.
2. Reusable routines and catalog editing; don't change historical snapshots.
3. Kotlin/Compose Wear OS + Room app: start, record and resume while disconnected.
4. Sync: shared contract, inbox/outbox, ACK, duplicates, interruptions and conflicts. Tests on phone/watch with disconnection and restart of both.
5. Statistics/progression per exercise and muscle group with an explicit definition of how sets are counted.
6. Health Connect: authorized import and idempotent reconciliation.
7. Manual logging of nutrition, macros, weight and measurements.
8. AIContextExporter + «Consultar con IA», formats and Sharesheet, with no remote calls.
9. Versioned JSON backup/restore of all implemented modules; integrity, migration and atomic restore. Encryption and a location provider later, without a backend.

Don't launch the full MVP until the backup/restore round-trip and the sync tests pass; the increment 1 APK is a development delivery. Watch priority comes before the other integrations once basic phone logging is complete.

## Primary references consulted

- [Drift: setup](https://drift.simonbinder.eu/setup/), [native database](https://drift.simonbinder.eu/platforms/vm/) and [migrations](https://drift.simonbinder.eu/migrations/).
- [Riverpod: consumers](https://riverpod.dev/docs/concepts2/consumers) and [GoRouter](https://pub.dev/packages/go_router).
- [Wear OS: client types](https://developer.android.com/training/wearables/data/client-types) and [Data Layer](https://developer.android.com/training/wearables/data/overview).
- [Health Services](https://developer.android.com/health-and-fitness/health-services), [Health Connect availability](https://developer.android.com/health-and-fitness/health-connect/availability) and [reading data](https://developer.android.com/health-and-fitness/health-connect/read-data).
- [Android Sharesheet and ACTION_SEND](https://developer.android.com/training/sharing/send).
- [Android: backup and transfer rules](https://developer.android.com/identity/data/autobackup).

Current increment: SQLite 9/Room 2, guided interface on both devices, offline daily records and explicit control handoff with a single writer. [Approved interface](approved-interface.md) and [implemented contracts](watch-training.md).
