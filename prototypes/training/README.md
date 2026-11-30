# V3 Prototype · Ritmo

Interactive phone and Galaxy Watch prototype for reviewing the design before changing Flutter and Compose. Local HTML/CSS/JavaScript, with no dependencies needed to view it.

```sh
bin/prototype.sh
```

Open <http://127.0.0.1:4173/> and reload if you already had it open. Another port: `bin/prototype.sh 4174`. `Ctrl+C` closes the preview. Opening `index.html` directly also works.

[Watch home and menu](previews/home-and-menu.png) · [Training](previews/phone-and-watch.png) · [Statistics and detail](previews/statistics.png) · [Sleep stages](previews/sleep.png).

The prototype's UI is in Spanish, like the app; button and screen names below are quoted as they appear.

## What to review

- **Cargar 6 semanas** loads sample workouts, runs, sleep, meals, water, weight/waist and heart rate. **Ver gráficas** opens Progreso. The samples are explicit records in the prototype's local state.
- **Inicio** shows the daily summary. It has no history list or calendar. Tap the activity time to open the day's activities; tap an activity to see its detail.
- **Activity detail** shows time, sets/distance, mean/max heart rate, per-minute average rate and a per-exercise breakdown. The selector filters heart rate by exercise. New prototype activities have no sensor: they are not filled with invented values.
- **Progreso** has charts by type: exercise, running, sleep, measurements, meals, water and heart rate. Periods of 7, 30 and 90 days. Tap the points to see values. Days without records stay empty.
- **Calendario** is inside Progreso, on its own screen. You can change month, select a day and see its activities and summary. The month and the selected date stay consistent. Going back from the detail keeps the calendar.
- **Rutinas** lets you create/edit routines and exercises with sets, reps and starting load. Edit and delete are at the top right of each library card. Deleting asks for confirmation and keeps saved workouts and the session in progress. You can delete all of them and create a new one from the empty screen. Badges are single-line: purple sets, green reps, warm lb and blue kg. The routine is copied when a session starts; editing it keeps the session you already started.
- **Comida y agua** has Comidas, Menús and Agua tabs. In **Menús → Crear menú** you define name, ingredients, kcal and macros per portion; each menu has edit/delete. **Registrar este menú** opens a meal with those values and its date/time. Editing or deleting the menu doesn't modify earlier meals. You can also log a custom meal directly.
- **Peso y cintura** is a single record with both values and date/time. Available on phone and watch. The profile holds name and height; BMI is computed from the latest recorded weigh-in. There is no separate editable weight in the profile.
- **Sueño** is presented as an automatic import when opening or returning to the app. It shows REM, deep, light and awake, with durations, percentages of the record and a timeline whose segments can be inspected. It includes sleep start, final wake-up, intermediate awakenings and percentage of time asleep. Progreso compares times per stage. The HTML uses a simulated local source, marked as such; there's no manual logging button. IDs are stable to avoid duplicates. Overlapping intervals are not counted twice.
- **Correr** starts the stopwatch directly. It doesn't ask for a time target. Distance is entered manually in this prototype. When finished it returns to Inicio.

## Watch

- Home has a daily summary and shortcuts to Entrenar, Correr, Medidas, Comida and Agua. It doesn't show a “Terminados hoy” list. Swipe to reach all the options.
- The arrow goes back to choosing an exercise; from the picker it goes back to the menu. It's subtle, with no background circle, and keeps its touch area. The stopwatch stays centered; the current set (1/4, 2/4…) appears next to the exercise name. Pause and Finish are wide buttons with text, separated from the timer.
- Controls are at least 48 logical px tall in this design. The frame scales as a whole in a narrow window; the layout doesn't shrink the controls to tiny icons.
- In a set, reps have **− / reps / +** buttons directly on the screen: each tap changes one rep, without opening an editor. Confirm the suggested values with Guardar. The load badges open the weight adjustment. The controls and the bottom actions fit on the round screen.
- In the daily summary, tap **Sueño → Ver fases** to see the night's times on the watch.
- Completed exercises go into the collapsed **Terminados** section, below the pending ones. You can reopen them or add an extra set.
- Medidas shows weight and waist together. Adjust each value and press **Guardar ambas**. Comida reuses the phone's menus and allows adjusting portions; water allows adjusting ml.
- Finishing saves the activity and returns both devices to Inicio. The link demo lets you review the disconnected behavior and the recovery of the phone view.

## Calculations and data

The performance score uses only routine completion: reps done relative to planned reps, capped at the planned sets. Extra sets stay in the records. Runs contribute time/distance, with no implicit targets or duration-based score.

Heart-rate charts use per-minute averages of the recorded samples. The per-exercise filter uses the samples' exercise ID. Strength volume is load in lb × performed reps. Menus and saved meals are separate entities; each meal keeps a copy of its values.

For sleep, time asleep adds up light, deep, REM and stageless sleep; it excludes awake segments. A record without stages keeps its duration, clearly identified as schedule-only. Gaps or contradictory stages stay unclassified: percentages and awakenings are never invented from incomplete information. Records that only say «dormido» (asleep) are not turned into specific stages either. The model supports the types of [Health Connect's SleepSessionRecord](https://developer.android.com/reference/androidx/health/connect/client/records/SleepSessionRecord). Sample stages are created only in the simulated source; old local records are not filled with fake stages.

The storage key is still `ritmo-ui-prototype-v1` to keep data from previous reviews. Old partial measurements keep their value and ID; the other value stays unknown. The old profile weight is kept as a suggestion, without inventing a dated weigh-in. New measurement records require both values.

The sample shortcuts and Reiniciar demo replace only this prototype's state. They don't read or delete SQLite, backups or the installed app's data.

## Files and validation

- `app.js`: prototype navigation, session and persistence.
- `routine_editor.js`: routine and exercise editing.
- `daily.js`: records, forms and daily summary.
- `sleep.js`, `sleep.css`: deterministic summary, stages, detail and sleep design.
- `menus.js`: menu library and editor.
- `analytics.js`: charts, calendar and activity detail.
- `demo_data.js`: six weeks of samples and simulated sleep import.
- `watch_views.js`: watch navigation and controls.
- `styles.css`, `daily.css`, `v3.css`: design and responsiveness.

Verified in Chromium: menu flows, combined measurements, automatic sleep without duplicates, charts of every type, heart rate per minute/exercise, calendar navigation and returning from activities, preservation of records from previous reviews, drafts when returning to the app, running without a target, large controls and simulated disconnection. The later review verifies one-tap reps, load editing, pause and saving on the watch; sleep stages and durations; and delete/cancel/delete-all routines, recreating one and keeping session and history. Layouts at 320, 360 and 412 px; no JavaScript errors.

The sleep calculation tests need no packages:

```sh
node --test prototypes/training/tests/sleep.test.cjs
```

They cover duplicate intervals, contradictory stages, partial data, old records, stageless sleep, invalid intervals and separate sessions.

The link and control handoff are design simulations. There are no sensors, GPS, real Health Connect or Data Layer in the HTML. Flutter and Kotlin remain unchanged during this review; the physical tests belong to the later Android implementation.
