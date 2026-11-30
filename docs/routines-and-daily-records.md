# Routines and low-tap logging

Ritmo 0.8.2+12 delivery, SQLite 9. Phone as the main source, no server.

## Entrenar

Entrenar → Mis rutinas lets you create and edit a plan with several exercises, each with a muscle group, target sets, suggested reps and starting load in lb. Rows keep their UUIDs when edited and reordered. Long-press the handle to drag; tapping it lets you move up or down. The order is stored in SQLite positions, travels to the Watch and is copied into new sessions. Dividers mark group changes without grouping or moving exercises automatically. «Nuevo entrenamiento» → «Usar una rutina» lets you select one of those plans or create one from the picker. Starting it copies its values into an independent session for the selected date and starts the stopwatch.

Starting the same routine on the same date again resumes its active session without duplicating exercises. If another session is active, you are offered to continue it or cancel. Only a session without sets can be replaced by the chosen routine, with explicit confirmation; the repository checks this condition again inside the transaction. An empty session also shows «Usar una rutina» in its detail.

The session offers an exercise picker without forcing the plan's order. Quick logging suggests the last real set of the same exercise and group; if there is none, it uses the routine's reps and load. You can save those values with one tap or correct them, count reps with +/− or start the counter from zero. Switching exercise keeps the values prepared on that screen. Each set is persisted when confirmed; targets never count as performed work. Saved sets remain correctable in the log below.

Editing or deleting a routine doesn't modify already started sessions or their history. The load adjusted during a session becomes the suggested load for the next one. Unconfirmed counter preferences are UI drafts; on reopen they are rebuilt from SQLite. The stopwatch and confirmed sets do survive closing.

## Meals and water

Comidas separates Diario, Mis menús and Alimentos. The bank stores name, portion (for example 100 g or one piece), kcal and optional macros. These are user-provided values, with no queries to external services. They can be edited, deleted and used directly in a meal or to compose menus.

Portions are adjusted in half-portion steps. They are stored as integer thousandths; kcal and macros are scaled with deterministic rounding per food. Unknown macros stay unknown, and incomplete subtotals are marked as partial. A menu stores copies of those values; using it creates an independent meal. Editing/deleting a food or menu doesn't recompute the past. A meal can also be saved as a menu. Older menus without a breakdown keep working with their manual kcal.

Each meal has an editable local date and time. Its time is independent of record creation: correcting it keeps the UUID and creation timestamp. The migration doesn't invent times for old meals. Planned meals don't count as intake.

Water offers 250/500 ml shortcuts, a custom amount, editable date/time, deletion, daily total and history with a chart. Two identical glasses are two separate records. It lives in Comidas, with an additional view from the calendar; it doesn't appear in Health or Inicio. It doesn't impose a medical hydration target.

## Deleting test records

The workout detail offers a trash button for active and finished sessions. History and Calendar allow deleting an individual session or run. The Carrera screen allows deleting a run in progress, stopping GPS and the stopwatch first. Meals, water, measurements and manual sleep also confirm their deletion; menus, foods and routines indicate that deleting a template keeps the records already created.

Sessions and runs use `deleted_at_ms` and idempotent operations. Strength sessions keep their deletion in the operation journal with revision and integrity. History, calendar, progression and last-value queries exclude deleted sessions; deleted runs don't add km either. Heart-rate windows are closed and readings from those activities are hidden, including packets received after the deletion. Their UUIDs are kept to deduplicate those transfers. Deleting imported copies is done from Samsung Health and doesn't delete data at the source.

## Reminders

[Ajustes → Recordatorios](local-reminders.md) stores times and toggles in SQLite. Meals, water, training and weigh-in each have an independent daily reminder, initially disabled. Only enabling a reminder requests the notification permission. «Probar aviso» sends a local one; tapping it opens the corresponding section and selects today.

## Sleep when opening Ritmo

With the Sleep permission already granted, opening the app, returning to the foreground or entering Sueño checks Health Connect for new data from the last 28 days. It doesn't open a permission dialog or query other categories automatically. The import button allows granting permissions explicitly or looking up earlier dates. There's a visible retry and a 60-second wait between automatic checks; no background service runs.

The importer's staging, validation, atomic commit and deduplication are reused. A failed read keeps the previous data and can be retried. Manual entries stay separate. It is an import of what Samsung Health shares, not sleep measurement by the phone nor a microphone/camera feature.

## Heart rate during activity

Pressing Play on strength or running opens a local association interval and receives heart rate from the Watch every five seconds while the app is alive. Pausing/finishing closes the interval. Intervals are stored in SQLite; a reading received after reconnecting is associated by its measurement timestamp, not by its reception time. If strength and running have stopwatches running at the same time, running takes priority for heart rate: a sample is never counted in both activities. Both system clocks must keep a consistent time.

On the Watch, open Ritmo and tap Entrenar or Correr to activate Health Services with sensor permissions. The health service shows a notification. It doesn't start sensors from a background listener nor replace another app's exercise. **When done, press Terminar on the Watch**; closing the interval on the phone doesn't end that remote service. The session screen shows recent readings, the mean of the readings, maximum and chart. A reading older than 15 seconds is shown as historical. Simulated ones are excluded from mean/max/chart. Standalone heart rate was removed from Health.

The phone process only receives while it is alive; Room keeps samples to recover from a disconnection or close. Returning to the foreground attempts a new reception. For a run recovered in a paused state, its last checkpoint is used as the end of the interval, avoiding attributing the lost period to it. The physical Watch 6 has not been tested, as the user requested. [Installation and contract](watch-pulse.md).

## Schema and migration

| SQLite 7 data | Use |
| --- | --- |
| `workout_routines`, `routine_exercises` | Templates with UUIDs, positions, groups, targets and starting load |
| `workout_sessions.routine_id`, new `session_exercises` fields | Snapshot of targets; informational reference to the routine, with no cascading deletion of history |
| `foods` | Local bank of values per portion; macros in milligrams |
| `components_json` in menus/meals | Versioned array of food snapshots and integer quantities |
| `meal_entries.minute_of_day` | Local time 0–1439; nullable for older data without a known time |
| `water_entries` | UUID, date, time, milliliters and creation |
| `pulse_windows` | Exclusive intervals per session/run; nullable end while active |
| `run_sessions.deleted_at_ms` | Idempotent run deletions, excluded from queries and statistics |
| `local_reminders` | Stable category, toggle, local minute 0–1439 and update timestamp |

Migrations 1/2/3/4/5/6 → 7 are transactional and delete no data. The SQLite 5 and 6 fixtures were captured before each schema change. The strength operation journal and the Watch v1 sample contract are kept; the session snapshot adds optional targets. The Data Layer transports samples/ACKs; Room and SQLite are the persistent databases.

Logging forms use `ui/form_page.dart`: full-height screen, scrollable body, 24 px margins and fixed actions above the keyboard. The Scaffold adjusts the available height only once; the actions are part of the same column as the content and don't add the keyboard space again. Short confirmations keep their dialogs.

[Verification](verification.md) · [Architecture](architecture.md) · [Code organization](code-structure.md)
