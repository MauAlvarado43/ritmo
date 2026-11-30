# Import Samsung Health history

Ritmo includes **Salud → Samsung Health** and access from Progreso. Import by period is read-only from Health Connect: dates, categories, system permissions and a copy in the phone's private SQLite. It uses no backend, Ritmo account or cloud API; it doesn't write or delete Samsung Health/Health Connect records.

## Prepare the S24 Ultra

1. Update Samsung Health and Health Connect when updates are available. On Android 14 or later, Health Connect is part of the system.
2. Open Samsung Health → Settings → Health Connect. Allow **Samsung Health to write** the categories you want to share. Granting Ritmo read permission doesn't enable Samsung's writing.
3. Open Samsung Health and sync the Watch with the phone. Ritmo queries Health Connect from the phone.
4. Install the updated APK without uninstalling:

```sh
bin/build.sh
adb -s <PHONE_ID> install -r dist/ritmo-phone-release.apk
```

5. In Ritmo open Salud → Samsung Health. Choose 30/90/365 days or a custom range, and categories. Tap **Autorizar e importar** and grant the chosen permissions in Android. From Sueño you can also open the import with that category preselected.
6. For older dates, enable **Solicitar acceso a datos antiguos**. The history permission is only requested if it is available and the range needs it. If you deny it, whatever Health Connect allows is imported and the limitation is shown.
7. Keep Ritmo in the foreground until it finishes. **Importar / actualizar** adds new or corrected records without duplicating them. Denied categories are skipped and identified in the result.

## What can be imported

| Category | Copy and presentation |
| --- | --- |
| Steps | Daily aggregate computed by Health Connect, filtered to Samsung Health; chart per day |
| Distance | Daily aggregate of shared distance, computed by Health Connect; chart in km |
| Sessions | Type, title/notes, interval and segments/repetitions when the source shares them; history with duration |
| Weight | Measurements in grams; chart in kg using each day's last measurement |
| Heart rate | Samples with timestamp/bpm; average per measurement date and per-record detail |
| Sleep | Interval, title/notes and available stages; chart of session duration, which may include awake time |
| Nutrition | Name, kcal and present macros; missing values are kept as unknown |

Availability depends on Samsung Health and on what it has written to Health Connect. Ritmo doesn't invent sets, loads, foods or samples. Imports keep the **Samsung Health** origin; they are not automatically added to Ritmo's manual strength, meal or running records, avoiding double-counting an activity recorded in both apps. The list shows up to 100 recent records; charts use all imported records for the period.

## Limits of older history

The history permission gives access to older data **already stored in Health Connect**. Without it, reads are limited to the 30 days before the first authorization and to later data. Ritmo checks availability; it doesn't assume the permission exists on every Android version.

Samsung documents transferring new or updated data when both apps are connected. That doesn't guarantee that all the history you see in Samsung has been transferred. Check its entries/origin in Health Connect → Data and access. Widening the dates in Ritmo doesn't recover records missing there.

For missing older data, Samsung offers **Samsung Health → Settings → Download personal data**. It's a possible second route. This increment **doesn't include a parser for that export**: a real file has to be reviewed to identify versions, columns, dates, units and associated files before implementing a reliable import. Ritmo doesn't ask for your Samsung password.

## Integrity and recovery

SQLite 4 added `health_records`, `health_heart_samples`, `health_import_jobs` and `health_import_staging`. SQLite 5 keeps those tables and adds profile, measurements and manual sleep; migrations from versions 1/2/3/4 don't delete data.

Versioned Android contract: category, origin, external ID, UTC timestamps, available offset, modification date and present data. UUID v5 derived from origin/category/external ID, and a UNIQUE constraint on that combination. If the source doesn't provide an offset, it is kept as unknown in the original content and the phone's time zone at import time is used to display it; later changing the phone's time zone doesn't create a fake revision or a conflict. Aggregated steps/distance use a stable identity per category/date; they are API aggregates.

Pages are validated and stored in staging. Only after all authorized categories finish and permissions are checked again are they published in a transaction. Same ID/content is a harmless retry; a newer version updates the record and replaces its child samples. Outdated versions are ignored. Same revision with different content produces a conflict and rollback. A failure or close keeps the previous copy; the next import restarts from the first page without duplicates and without reusing potentially expired tokens.

It is an **imported copy**, not a two-way mirror: later deletions in Samsung don't automatically delete local copies. An empty result is not interpreted as a deletion. **Borrar copias importadas** deletes this module's data after confirmation; it doesn't delete manual records or the source. Revoking permissions doesn't delete stored copies either. Background reads are not requested. Sleep checks for new data from the last 28 days when Ritmo opens/resumes in the foreground, only with permissions already granted and without requesting new ones. [Current flow](routines-and-daily-records.md).

## Verification

SQLite tests: 3 → 4 migration, preservation, staging, interruptions, repeated pages, integrity/origin, updates/conflicts, partial permissions, units and sample dates. UI: entry from Progreso, import, weight chart and repetition without duplicates. The reach of real Samsung history needs to be checked on the S24 Ultra; that test has not been done yet.

Official references: [Samsung/Health Connect](https://developer.samsung.com/health/blog/en/accessing-samsung-health-data-through-health-connect), [historical reads](https://developer.android.com/health-and-fitness/health-connect/read-data), [aggregation](https://developer.android.com/health-and-fitness/health-connect/aggregate-data), [SDK](https://developer.android.com/jetpack/androidx/releases/health-connect) and [Samsung personal data download](https://www.samsung.com/us/support/answer/ANS10001379/).

SQLite 7 keeps the imported history. The automatic Sleep check reuses the importer and its deduplication rules; it doesn't merge or delete manual records.
