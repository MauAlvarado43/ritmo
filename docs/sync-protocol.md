> Current implementation of watch sessions: [protocol 2](watch-training.md). This document keeps the future design for general operations; not all of its entities are synced yet.

# Phone ↔ watch contract (design, no transport yet)

## Authority and identity

The phone holds the canonical revisions. Each installation has a persistent UUID `deviceId`, distinct from the Data Layer node ID. The same applicationId and compatible signing certificates on the phone/watch APKs are Data Layer requirements. Detect availability and pairing before transporting. Without a connection, Room can still record and query sessions/sets.

`protocolVersion = 1`, independent `schemaVersion`, UUID v4 for entities, operations and transfers. UTF-8 JSON, Unix UTC ms timestamps, integers for scaled units. An unknown version produces `unsupported_version` without clearing the queue. The old client stays read-only for aggregates of an unsupported version. Validate size, types, bounds, IDs, FKs and the linked sending device before applying. The Data Layer is transport; it's neither a database nor a commit confirmation.

## Operation envelope

```json
{
  "protocolVersion": 1,
  "operationId": "UUID",
  "deviceId": "UUID",
  "entityType": "workout_session",
  "entityId": "UUID",
  "kind": "session.snapshot",
  "baseRevision": 7,
  "deviceSequence": 19,
  "occurredAtMs": 1791820800000,
  "payloadSha256": "hex SHA-256 of the exact UTF-8 bytes of the payload",
  "payload": {
    "session": {},
    "exercises": [],
    "sets": []
  }
}
```

UUIDs use the canonical lowercase representation. `baseRevision` is the last **canonical revision known** to the watch, not a provisional local revision. `deviceSequence` and operationId never change on retry. Only one operation per aggregate can be in flight. If many modifications were made offline, coalesce the unsent operations into a snapshot of the latest version, preserving the local journal. Never change the payload of an already published operationId. Once the ACK is received, rebase the not-yet-sent modifications on the new canonical revision and assign a new operationId. Don't reuse a local revision as the remote authority.

The phone's current journal includes `localRevision`, `baseLocalRevision` and `kind=local.session.snapshot`. It isn't the wire protocol directly: the future engine will convert it and distinguish local/canonical revisions. Don't transport a watch local base as if it were canonical. Snapshots contain stable IDs for all sets; omitting a set in an accepted snapshot represents its deletion relative to the known base. Store the base to detect that difference and produce tombstones.

## Application and ACK

1. Room commits record + outbox in one transaction before showing «guardado».
2. Reconnection/capability announces UUID and version. The sender retrieves the outbox and exchanges the last applied canonical cursor. Bluetooth/node ID doesn't determine record ownership.
3. The receiver validates bytes/hash, envelope and aggregate. It looks up `operationId` in the inbox. Same ID + same hash returns the previous durable result; same ID + different hash is rejected as a collision/corruption.
4. In a phone transaction: insert the inbox receipt, apply the aggregate only if baseRevision matches, increment the canonical revision and change cursor; or store the conflict. Commit first, ACK afterwards.
5. ACK: `{protocolVersion, operationId, result: applied|duplicate|conflict|rejected, canonicalRevision, changeCursor, payloadSha256, conflictId?, reason?}`. `duplicate` includes the original result, even if it was a conflict/rejection. A transport ACK is not an application ACK.
6. The sender marks the ACK in Room within a transaction. It only purges operations after applying the canonical snapshot and retention; a `conflict` is not marked as applied. Rejected stores the reason and keeps the data for correction. If the ACK is lost, resend the same operation and get the same result.
7. The phone publishes canonical snapshots/changes from the cursor. The watch confirms their durable application. Persist cursors per pair and per database generation, not just in memory. Retain tombstones until all active devices confirm.

## Explicit conflicts

- A new unknown session UUID can be accepted with base 0. Its exercises and sets must belong to the aggregate; no UUID may be associated with another session.
- If `baseRevision != canonicalRevision`, keep both versions and the base in `sync_conflicts`; never silently replace data. Two active sessions across devices also require deciding which one to continue; store both captures without loss.
- The phone UI offers keeping the phone's, keeping the watch's or resolving per exercise/set. Show differences in load, reps, deletions, timestamps and origin. Merging independent additions can be proposed by UUID, but the user reviews the resolution. Timestamps are informational; clock changes don't pick winners.
- Resolving creates a new canonical operation referencing the conflictId and candidate revisions. Check the revision again to prevent resolving on top of an outdated version. Publish the resolution and ACK to both devices. Original captures are kept for audit.
- Finishing vs. late watch changes, deletion vs. edit and two updates to the same set always go through a conflict. Cancel/delete uses a versioned tombstone and never makes captures disappear without resolution.

## Transport, interruptions and recovery

Use `DataClient` with immutable paths `/fitness/v1/op/<operationId>` and `/fitness/v1/ack/<operationId>` for small payloads. `MessageClient` only as an availability hint: it doesn't guarantee offline retry. Filter by path, peer and version. The Kotlin listener persists entries in durable storage even if Flutter is not active; a later worker hands them to the repository. Delete DataItems only after ACK and durable recovery. Enumerate pending items on reconnect: don't rely exclusively on callbacks.

Product limits: 32 KiB chunks, small envelope, 10 MiB transfer limit and configurable total quota. A DataItem has a 100 KB payload limit according to the [documentation](https://developer.android.com/training/wearables/data/data-items). For large snapshots, use an Asset or chunks with a manifest `{transferId, operationId, chunkCount, byteLength, totalSha256, chunkHashes}`; each chunk is identified by `(transferId, index)` and stored in Room/SQLite before the receipt. Validate limits to avoid exhausting storage.

Resume by querying the bitmap of persisted chunks; send only the missing ones. Reordering and duplicates are harmless. Reassemble into a temporary file, validate the full length/hash and then apply the operation/inbox in a transaction. Don't modify entities with a partial transfer. If ChannelClient is used, keep the same checkpoint/retransmission scheme, since the channel is not persistence.

Backoff with jitter, 2 s initially up to 5 min; the local scheduler respects battery/connectivity and allows «Sincronizar ahora». Pause if space runs out and show the pending state; never discard sessions. A restart at any step reads the checkpoints. After reinstalling/restoring the phone, a new `databaseGenerationId`, a new deviceId and a reconciliation handshake are used; old cursors are not valid. Before resetting the watch, upload or export its pending captures.

## Test criteria for the sync increment

Identical duplicate and different hash; out-of-order delivery; lost ACK; interruption before/after commit; restart of both; chunk loss/reordering; out of space; session recorded while disconnected for days; manual clock change; concurrent finish; delete/edit; phone restore with a pending watch; unknown version; unexpected peer; tombstone retention. All of them must preserve recorded data and produce an observable state without double counting.

References: [Data Layer clients](https://developer.android.com/training/wearables/data/client-types) and [Data Layer requirements](https://developer.android.com/training/wearables/data/overview).
