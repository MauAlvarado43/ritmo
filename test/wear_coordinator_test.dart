import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';
import 'package:fitness_local_first/features/wear/application/wear_sync.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

import 'support/fake_watch_bridge.dart';
import 'wear_sync_test.dart' show session, snapshot;

Future<void> until(FutureOr<bool> Function() predicate) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!await predicate()) {
    if (DateTime.now().isAfter(deadline)) {
      fail('Automatic synchronization did not recover.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
}

void main() {
  test('automatic reconnection and interrupted ACK recover without user sync action', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    final bridge = FakeWatchBridge()
      ..online = false
      ..failAck = true;
    final transfer = snapshot(session(complete: true));
    bridge.incoming.add({
      'payloadJson': transfer.payload,
      'sha256': transfer.hash,
    });
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        watchBridgeProvider.overrideWithValue(bridge),
        wearSyncIntervalProvider.overrideWithValue(
          const Duration(milliseconds: 50),
        ),
      ],
    );
    final listener = container.listen(wearSyncProvider, (_, _) {});
    try {
      await until(() => container.read(wearSyncProvider) != null);
      bridge.online = true;
      await until(
        () async => await WorkoutRepository(db).getWorkout(transfer.id) != null,
      );
      expect(bridge.acknowledgements, isEmpty);
      bridge.failAck = false;
      await until(() => bridge.acknowledgements.isNotEmpty);
      expect(bridge.acknowledgements.first['hash'], transfer.hash);
      expect(
        (await WorkoutRepository(db).watchHistory().first).single.setCount,
        1,
      );
      expect(bridge.catalog, contains('"version":2'));
    } finally {
      listener.close();
      container.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await db.close();
    }
  });
}
