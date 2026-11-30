# Increment 2: journal, running, nutrition, heart rate and charts

Agreed requirements: logging per day and muscle group, sets in lb suggested from the last real value, stopwatch, manual/GPS running, history/calendar, kcal per meal, reusable menus, statistics with charts and a visual identity. No backend, account or commercial API. The user asked to prepare the Watch 6 integration without connecting/testing their physical watch during this session.

## Data and migration

SQLite version 3: add a calendar date `performed_on` independent of the creation timestamp, session focus, accumulated stopwatch/active segment, an exercise catalog by normalized name + group, and the original load in thousandths of a lb. Keep previous grams without converting them destructively; new lb loads keep their original decimal and derive grams with a deterministic conversion. Existing history is assigned to a day using its stored start offset, not the current time zone.

Add runs (date, manual/GPS source, status, active time, accumulated distance and checkpoints), GPS points, menus, meals (planned/eaten) and heart-rate samples. UUIDs for records; workout operations stay in one transaction together with their journal. Syncing full workouts and backing up the new modules are not implemented yet.

## Sensors and real limits

GPS running requires precise location chosen by the user and location services enabled. Play requests permission, saves the session and listens for positions; pause stops listening and avoids joining the path walked while paused. A foreground location service/notification while recording. No remote maps. Filter poor accuracy, repeated points, impossible jumps and long gaps; GPS distance is presented as an approximation. Points and checkpoints are stored locally. After process death, recover paused at the last checkpoint, without inventing route or time for the lost period. Manual running allows entering distance/time even without GPS or for a treadmill.

The phone doesn't invent a heartbeat measurement. A Kotlin/Compose companion for Wear OS uses Health Services and its capabilities/permissions, Room for pending samples and the Data Layer to transport them. The phone imports real samples idempotently and acknowledges after the commit; the watch keeps data offline. Old readings show their age and are not labeled «en vivo» (live). A real measurement requires wearing the watch and testing its permissions/capabilities; on the emulator, simulated heart rate is identified as simulated. Full Health Connect remains for a later increment.

## Interface

«Ritmo» identity: dark background, lime accent, cards with clear hierarchy and an original vector symbol. Navigation Diario / Calendario / Carrera / Comidas / Progreso. No fake statistics or preloaded workout/meal lists. The calendar marks days with records; the journal shows the chosen date. Menus are editable templates, and using one copies its data into the meal entry, so editing the menu never changes the past.

Progress queries SQLite in a transaction and supports 7/30/90-day periods. Touch charts show sets, km and kcal by date; lines for real max load per exercise and the daily average of real heart-rate samples; distribution of sets per muscle group. Only finished sessions/runs and eaten meals count towards totals. The kcal average uses days with records, and simulated samples are excluded from heart rate. The date axis respects the real spacing between records. Changes to existing values invalidate aggregates even if the row count doesn't change.

## Required verification

v1/v2 → v3 migrations without data loss; original dates; exact lb conversion and recovery of the last value per exercise/group; stopwatch pause and recovery; GPS filters and cut/pause; planned meals excluded from intake, menu snapshot; heart-rate deduplication/conflict; statistics calculation and exclusion of simulated samples; chart updates after editing; daily/calendar UI; phone and watch APK builds. Android/emulator can be verified now; the physical Watch 6 is postponed at the user's request.

References: [Geolocator](https://pub.dev/packages/geolocator), [Health Services](https://developer.android.com/health-and-fitness/health-services), [Data Layer](https://developer.android.com/training/wearables/data/overview).
