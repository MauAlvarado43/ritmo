# Shared training · protocol 2

The phone keeps the canonical history in SQLite 9. The watch stores routines, menus/foods, sessions and daily records in Room 2, even without the phone. The Data Layer transports envelopes and confirmations; it doesn't replace the databases. [Approved interface](approved-interface.md).

## Contracts

- `/fitness/v2/catalog`: version 2 JSON with routines, latest real values, menus/foods, daily summary, active session, deletions and the request to return control. SHA-256 of the exact bytes; only the phone publishes it. Sessions and meals keep their copy even if a template changes.
- `/fitness/v2/session/<UUID>`: version 2 cumulative session (`workout`/`run`); origin, increasing revision, UTC/offset, stable UUIDs for exercises/sets, stopwatch segments, guided phase and exercise choice intervals. The current writer persists before publishing.
- The same transport accepts version 1 `daily` envelopes (meal/water/weight+waist with date/time) and `control` envelopes (a `take-watch` request for an existing session). Stable UUID, immutable hash and payload; retried until confirmation is received.
- `/fitness/v2/ack/<UUID>`: exact ID, revision and hash, after the SQLite commit. Room keeps records after the ACK and cleans up the DataItems. A resend never duplicates or resurrects a deleted record.

## Single writer and conflicts

`owner`, `ownerGeneration` and `writerDeviceId` identify the writer. The other device's session is shown mirrored, with «Continuar aquí» or «Continuar desde el celular».

To hand off to the watch, a request is stored in Room. The phone validates the generation, keeps the time and sets in a transaction, increments the generation and publishes the grant. Only then does the watch record. To return to the phone, the phone publishes a request; the Watch closes its segment, increments the generation and stores the handed-off snapshot in Room. The phone requires its pending request and the writer identity, applies the snapshot and confirms. Until the confirmation arrives it is not considered transferred. A run received on the phone requires authorized GPS; if the permission fails, it stays paused.

Previous generations are ignored without overwriting; unauthorized writer/generation changes and a different hash for the same revision are rejected. If different active sessions exist, the conflict is kept pending: finishing the local one allows applying the other, or it can be discarded explicitly. One session is never silently replaced by another. Phone tombstones are communicated to the Watch and prevent resurrection.

## Recovery and sensors

Each change is committed first in Drift/Room. Callbacks, WorkManager and periodic polling resend pending items; the screen doesn't require a sync button. With the Flutter process closed, the Watch keeps the queue; the phone imports when Ritmo is opened or kept active. Permanent background execution of Flutter is not promised.

The stopwatch keeps the accumulated time and the start of the active segment, including after a control change. Pause excludes that time. Running doesn't ask for a target; Health Services provides real accumulated distance if the capability exists, and uses GPS if authorized. Manual distance is an explicit override. Heart rate and sensors are optional: their failure never blocks sets/time, and emulator data is labeled as simulated.

## Validation

`bin/check.sh`: contracts, migrations, data and Flutter walkthroughs. `bin/check-android.sh`: Kotlin. `bin/test-watch.sh emulator-5556`: Room migration, reopen/ACK and offline data; only accepts Wear emulators. The fixture disables its emulator's transport so no test data is sent.

[Results](verification.md) · [Installation](watch-pulse.md). API references: [Data Items](https://developer.android.com/training/wearables/data/data-items), [Data Layer events](https://developer.android.com/training/wearables/data/events), [Health Services](https://developer.android.com/health-and-fitness/health-services/active-data).
