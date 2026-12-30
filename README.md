# Ritmo

A personal workout log for the Galaxy S24 Ultra and the Galaxy Watch 6. No account, no server and no internet: the
release does not even ask for the permission. The UI is in Spanish.

It shares its screens with Magnesia, the commercial app for gyms, built to keep everything on the phone.

- **Train:** routines by day, sets with the last weight filled in, plates to load, rest timer and records. Past
  workouts can be written down or corrected.
- **Exercises:** 796 in the catalog, each one with its own 3D animation and the muscles it works. One can record new ones with the
  camera.
- **Body:** weight, eight measurements, BMI, estimated body fat, and progress photos to compare.
- **Food:** calories and macros, water, and a diet to check off.
- **Progress:** strength per exercise, sessions per week, which muscles have worked, calendar.
- **Watch:** trains without the phone, with heart rate and distance.
- **Samsung Health:** sleep with its stages, steps and weight, through Health Connect.
- **Reminders, color, light and dark, and backups** in one file, with photos and videos inside.

## Run it

```sh
bin/setup.sh
bin/check.sh                 # analysis and tests
bin/build.sh                 # dist/ritmo-phone-release.apk
bin/build-watch.sh           # dist/ritmo-watch-release.apk
```

## Releases

`.github/workflows/release.yml` runs on every push to `main`. When the version in `pubspec.yaml` has no
[GitHub release](../../releases) yet, it runs the tests, builds the APKs of the phone and the watch and publishes them.
Pushes that keep the same version do nothing, so the usual way is to commit the changes and then `bin/release.sh`.

Every release has to be signed with the same key as the installed app, or Android refuses the update. GitHub has it in
three secrets that `bin/ci-key.sh` sets once: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD` and
`ANDROID_KEY_ALIAS`. The workflow stops if the signature is another one. `android/key.properties` and the `.jks` never go
into the repo.

[All the scripts](bin/README.md) · [Install it on the phone](docs/run-on-galaxy.md) ·
[**Updating from 0.8**](docs/updating-from-0.8.md) · [Reminders](docs/local-reminders.md)

## Shape

| Where | What |
| ----- | ---- |
| `lib/app`, `data`, `devices`, `domain`, `features`, `ui` | Shared with `magnesia-app` (its README says what each one is); `bin/from-magnesia.sh` brings its changes |
| `lib/core/config.dart`, `lib/ui/brand/logo.dart` | Ritmo's name, color and logo |
| `lib/core/clips.dart`, `assets/clips/` | The 3D animation of each exercise |
| `lib/local/` | What only Ritmo has: color, reminders, backup, and the import from 0.8 (`old_*.dart`) |
| `lib/features/coach/` | Empty: nobody coaches anybody here |
| `android/app/` | Health Connect, watch, reminders |
| `android/wear/` | The watch app, from `magnesia-watch` |

A change to a shared file goes in Magnesia first, or the next `bin/from-magnesia.sh` overwrites it.

3D animations: [free-exercise-3d](https://github.com/webmatehq/free-exercise-3d) (CC0), and [ours](tool/animations/README.md) with
its mannequin. Exercise data: adapted from MoveKit (CC BY 4.0), with our own names and more exercises.
Body map: react-native-body-highlighter (MIT).
