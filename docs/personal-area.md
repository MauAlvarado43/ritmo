# Profile, measurements, sleep and navigation

Version 0.8.0 organizes four destinations: Inicio, Entrenar, Progreso and Tú. [Current screens and flows](approved-interface.md).

Tú stores name, height, goals, preferences and the APK's native version. Weight and waist are recorded together in Medidas with date/time. Previous partial entries are kept, and their unknown time stays nullable in SQLite 9. Imported weight keeps its origin.

Inicio shows the daily summary; history and calendar are in Progreso. Tapping activity opens the date's workouts/runs and their detail. Nutrition includes Comidas/Menús/Agua; water doesn't belong to Health.

Sleep is imported on open/resume, only if Health Connect is already authorized. It shows the received intervals/stages, REM/deep/light/awake, time asleep, hours, awakenings and percentages. Overlapping intervals are merged, stages are clipped to the session and conflicts stay unknown; unavailable stages are not shown as zero. Previous local entries remain available for correction/deletion.

Goals chosen by the user are not turned into medical recommendations. The training score only measures completion of the recorded plan. [Persistence and tests](verification.md).
