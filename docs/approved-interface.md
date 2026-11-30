# Approved interface · Ritmo 0.8.2 / Watch 0.5.1

Native implementation of the `prototypes/training/` prototype, on top of the existing Flutter/Drift and Compose/Room code. It adds no servers or external services.

## Phone

- **Inicio:** date, exercise/run time and activity detail when tapped; performance, sleep, meals and water. Measurements are reached from the summary. It does not include the history/calendar.
- **Entrenar:** tapping a card opens its detail (exercises, sets, reps and loads); only play starts the session. It also allows creating a free workout; routines are editable and deletable, exercises have sets/reps/starting load. The bank keeps the latest real values, without turning targets into performed sets. In the editor, long-press the handle to drag; tapping it offers move up/down. Saving preserves each exercise's UUIDs and values. Group dividers follow the chosen order, even when groups alternate.
- **Session:** choose any exercise → confirm reps/load → save → suggested rest → next set or another exercise. Completed ones move to a section at the bottom. Pause and finish are separate controls, with icons and amber/coral tones. Finishing requires confirmation and leads to Inicio. A session with no sets can be closed without saving; the routine is kept. Secondary actions leave at least 12 dp between buttons.
- **Progreso:** charts for exercise, running, sleep, measurements, meals, water and heart rate; 7/30/90 days. Separate calendar, and navigating back keeps its date. Days without records are not drawn as observations.
- **Tú:** profile, height, goals and settings/version. Weight belongs to measurements. Weight and waist are saved together, with date/time; the migration keeps previous partial records and unknown times.
- **Comida:** Comidas/Menús/Agua tabs. Create/edit/delete menus, food bank, portions and editable time. Each meal stores a copy: changing the menu later doesn't change its history. Missing macros remain unknown.

The score is the average completion of each routine's planned reps, capped at its planned sets. Extra sets don't increase the score, and runs contribute time/distance, with no mandatory target or invented evaluation.

## Watch

Home with a summary and five actions: Entrenar, Correr, Medidas, Comida and Agua. Routines/menus/foods are kept offline. Weight and waist are confirmed together. Meals and water are stored in Room before sending, with the watch's date/time.

The set uses a circular screen: stopwatch/heart rate, `1/4` next to the exercise, direct −/+ **reps** controls, load in lb/kg badges and Guardar serie. The signs have a small outline inside 48 dp touch areas. Pause and Finish use icon and text, amber/coral colors and their own spacing. System back returns to the picker; no arrow is overlaid on the stopwatch.

In the picker only the list scrolls: pause and finish stay visible. Completed exercises are grouped at the bottom. Tapping a routine opens its detail before starting. On small screens with enlarged text, the set screen scrolls and leaves bottom margin for the controls.

Running starts the timer without asking for a target. It queries Health Services capabilities; accumulated distance and GPS are optional depending on support/permissions. Distance is never computed from time. If there is no compatible reading, distance can be entered explicitly. Heart rate comes from the watch; the phone has no heart-rate sensor implemented. A phone session mirrored on the Watch can measure while its app is visible and already has permissions; starting sensors in the background is not promised.

## Sleep and details

New sleep data is checked when Flutter opens/resumes if Health Connect is already authorized. Sleep detection is not simulated and new permissions are not requested automatically. Intervals are clipped to the session, duplicates are merged and awake time is excluded from total sleep. A stage conflict is marked as unknown. The UI shows stages, percentage, start/end time and awakenings; it never presents a missing stage as zero.

The activity detail shows per-minute averages of real samples. While choosing an exercise, real intervals are recorded so its heart rate can be filtered. Older sessions without those intervals show only the whole session. Simulated emulator readings are excluded.

## Order, groups and forms

The editor uses a single scrollable list for reordering, with a handle per exercise and move up/down alternatives. The detail and the picker during a session show the same order; a divider appears when the group changes and no automatic sorting is applied. Editing a template doesn't alter previous sessions.

Antebrazo, Lumbar, Trapecio, Cuádriceps, Isquiotibiales, Aductores, Abductores and Pantorrillas are included (forearm, lower back, trapezius, quadriceps, hamstrings, adductors, abductors and calves), keeping previous categories such as Espalda and Piernas. The labels travel in the Watch catalog and don't require changing Room.

Forms reserve margin inside the scrollable area for their floating labels. The header and actions stay outside the scroll; the keyboard still produces a single height adjustment.

## Persistence and upgrade

SQLite 9 adds nullable `body_measurements.minute_of_day`; migrations 1–8 preserve data. Sleep stages already live in the Health Connect payload. Guided state, choice intervals and control use `local_metadata`; idempotent receipts use `wear_receipts`. Room stays at version 2.

[Protocol and recovery](watch-training.md) · [Run on the S24 Ultra](run-on-galaxy.md) · [Validation and limits](verification.md). Full backup and AIContextExporter integration remain in separate increments; this delivery implements the reviewed design.

Native screenshots: [Phone home](previews/phone-home-native.png) · [Set on Wear OS](previews/watch-guided-native.png) · [Picker on Wear OS](previews/watch-picker-native.png) · [Routine detail](previews/phone-routine-native.png) · [Editor with ordering](previews/routine-editor-native.png) · [Group dividers](previews/routine-groups-native.png) · [Phone controls](previews/phone-session-native.png). The watch shows an isolated emulator fixture; its heart rate is marked as simulated.
