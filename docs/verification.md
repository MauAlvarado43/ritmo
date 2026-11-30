# Verification · October 14, 2026

Delivery: **Ritmo 0.8.2+12**, SQLite **9**, Watch **0.5.1 (7)**, Room **2**. [Implemented interface](approved-interface.md) · [Contracts](watch-training.md).

| Check | Result |
| --- | --- |
| Flutter | Formatting, analysis with no issues and **101 tests** for persistence, calculations, contracts and UI |
| Kotlin | **14 tests**: 6 for schedules and 8 for transitions/units/stopwatch/control |
| Android phone | **15 walkthroughs**: profile/measurements/sleep, routines/menus/water, SQLite reopen, finishing to Inicio, manual run, Health Connect, deletions, five forms with the real keyboard, detail/play with empty close, dragging and moving exercises up/down, saving the order and adding forearm |
| Android Wear | **4 Room tests**: 1 → 2 migration, reopen/exact ACK, offline catalog/journals, distance across a writer change and episode restart; old metrics are not added again |
| Guided session | Free choice, real defaults, saving only once, rest, completed exercises, extra sets and finishing |
| Control | UUIDs/sets/distance preserved; single generation, rejections and old snapshots never overwrite |
| Recovery | Disconnection and interrupted ACK; confirmation after commit and automatic retry |
| Sleep | Real stages, clipping/merging of intervals, awakenings, gaps and conflicts; awake time excluded from total sleep |
| Migrations | SQLite fixtures 1/3/4/5/6/7/8 → 9 preserve data; previously unknown times stay null |
| UI | 320 × 640 Flutter screen with 200% text; forms with the Android keyboard; 454 × 454 circular Wear (227 and 216 dp): separate set controls; fixed actions while the picker scrolls; enlarged text with scrolling |
| APK | Both releases in dist/, same application ID and local development key; signatures and exact copy verified |

The phone's Android tests use temporary databases and substitute the transport and the reminder scheduler. The Wear emulator fixture disables its transport to avoid sending samples to a personal device. The normal app on the phone emulator was reinstalled with `install -r`, keeping its private database; the integration APKs were not left as the main entry point.

The five forms were checked with the real IME open. The tests wait for a stable geometry before tapping actions and distinguish card bodies from their start buttons.

## Limits of this validation

This fix is based on the user's screenshots and comments from their devices. The agent validated the new APKs on emulators; their comfort on the physical S24 Ultra/Watch 6 still needs confirming, along with the real link, Health Services capabilities/permissions, GPS, sensor accuracy and a real Samsung import. The emulators were not paired: the sync tests validate transactions/protocol and substituted transports, without claiming an end-to-end physical connection. Emulator heart-rate samples are marked as simulated and excluded from statistics.

Canonical Watch import happens while Flutter is open; Room keeps pending items when the phone isn't nearby or its process is closed. Control handoff requires confirmation and doesn't promise to transfer without a connection. Full backup and AIContextExporter remain in separate increments.

## Controls and navigation fix

Tapping a routine opens its detail without creating a session; play starts it. Reactive editing, defaults, control separation and cancel/confirm when closing without sets were verified. A sleep test depended on the current time and looked for the awakening on «today» after midnight: it now selects the real day of the test interval.

On the Wear emulator, the UI walkthrough covered: choosing an exercise, one-tap +/−, saving, pause/resume, finishing, viewing a routine without starting it and starting explicitly, closing empty. Screenshots of the circular area and its bottom controls were reviewed. The picker keeps pause/finish outside the scrollable list. SQLite 9 and Room 2 did not change.

## Routine editing and groups

SQLite tests verify that reordering keeps UUIDs, sets, reps and load after closing/reopening the database. The Wear catalog and new sessions follow the positions; the previous session keeps its copy. Antebrazo and seven additional groups are checked, without renaming existing ones.

The UI is tested with real dragging, the move up/down menu, alternating groups and a populated field under the header. The new screenshots use a synthetic template in the emulator's normal app. Its removal was left pending when the emulator disconnected after the capture; no personal devices were used. The editor has a single scroll and inner margin for the floating label. The picker during training keeps the template's order; dividers don't regroup exercises.

## Release artifacts

- phone: `dist/ritmo-phone-release.apk`, 24,819,254 bytes, SHA-256 `8fe2bfb3d697b70e1369ccd205819d2e68f5cfa68d7f1ea6e9efebf79b812161`.
- watch: `dist/ritmo-watch-release.apk`, 24,537,028 bytes, SHA-256 `091351261d851218ca0bd31f87d319f4774a8fc05927002e52b3ebb83fe2813a`.
