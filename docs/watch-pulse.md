# Ritmo · Training and heart rate on the Galaxy Watch 6

Kotlin + Jetpack Compose for Wear OS companion, Health Services, Room and Data Layer. The APK is ready to install and test later: the user asked not to connect/test the physical watch during this session. Don't claim accuracy, connectivity or sensor compatibility until verified on their Watch 6.

## Build and install

```sh
bin/build.sh
bin/build-watch.sh
```

The scripts build release by default. Two separate APKs with **the same application ID and local development key** so the Data Layer pairs them:

- Phone: `dist/ritmo-phone-release.apk`.
- Watch: `dist/ritmo-watch-release.apk`.

On the watch, enable developer options and wireless debugging; the ADB connection uses the IP/port shown by the device. If it asks to pair, use `adb pair <IP:PAIRING_PORT>` and then `adb connect <IP:DEBUG_PORT>`. Never assume both ports are the same. Check IDs with `adb devices -l`; the phone and Watch must stay paired through Galaxy Wearable for the Data Layer.

```sh
adb -s <PHONE_ID> install -r dist/ritmo-phone-release.apk
adb -s <WATCH_ID> install -r dist/ritmo-watch-release.apk
```

## Measure

1. Create a routine on the phone and open Ritmo to send the catalog. On the Watch choose Entrenar and the routine, or Correr. Authorize sensors/activity and, for location, the optional GPS permission. Health Services validates the real capabilities.
2. The watch starts the stopwatch and stores sets locally. Pause/Finish control the session and the measurement. You don't need to create another session on the phone.
3. To continue an existing session on the other device, use its handoff button and wait for the confirmation. It keeps the same UUIDs, sets, time and distance. If a phone session is mirrored on the Watch and sensor permission is already granted, its visible app can measure heart rate without creating another workout.
4. The phone detail shows per-minute averages, mean/max and per-exercise associations when recorded selection intervals exist. Simulated samples are excluded; missing data stays empty.
5. If Samsung Health is recording another exercise, Ritmo reports the conflict and doesn't replace it. The sensor never blocks saving sets or time. Watch GPS/distance requires capabilities and permissions; it doesn't invent a route.
6. Import resumes when Ritmo is opened/kept active on the phone. Room keeps pending items even if the phone isn't nearby. There's no mandatory manual sync.

BODY_SENSORS permissions up to API 35 and READ_HEART_RATE from API 36; sensors are started from the visible app. [Android health service restrictions](https://developer.android.com/develop/background-work/services/fgs/service-types#health).

## Heart-rate contract and recovery

Versioned JSON sample: `version`, `id` UUID, persistent `deviceId` UUID, `bpmMilli`, `measuredAtMs` UTC and `simulated`. SHA-256 of its exact UTF-8 bytes. Room stores the sample **before** publishing `/fitness/v1/pulse/<id>` on the Data Layer. Roughly one sample stored every five seconds; Health Services may deliver updates at another rate.

The phone validates schema/ranges/hash and stores the batch in a SQLite transaction. Identical UUID/hash is a harmless duplicate; the same UUID with another hash produces a conflict and is not acknowledged. After the commit it publishes `/fitness/v1/pulse-ack/<id>` with the hash. The Watch verifies the ACK, stores it in Room and cleans up the operation/ACK DataItems; the historical sample stays in Room. Opening/syncing rereads persisted ACKs and resends pending ones to recover interrupted callbacks or transfers. Lack of connection never discards samples.

Pending watch data must be synced before deleting its installation. Heart-rate samples use this protocol; sessions, sets, daily records and handoffs use [watch-training.md](watch-training.md).

References: [ExerciseClient and permissions/capabilities](https://developer.android.com/health-and-fitness/health-services/active-data), [Room](https://developer.android.com/jetpack/androidx/releases/room) and [Wear OS Data Layer](https://developer.android.com/training/wearables/data/overview).

Offline training, contracts and limits: [watch flow](watch-training.md). Measurement starts with the watch session and ends when it is paused, finished or discarded.
