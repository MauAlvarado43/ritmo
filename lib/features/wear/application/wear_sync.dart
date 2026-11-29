import 'dart:async';
import 'dart:convert';

import 'package:fitness_local_first/features/running/application/run_tracker.dart';

import 'package:fitness_local_first/domain/failures.dart';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';
import 'package:fitness_local_first/features/wear/data/wear_repository.dart';
import 'package:fitness_local_first/features/wear/domain/wear_snapshot.dart';
import 'package:fitness_local_first/features/wear/domain/wear_daily_record.dart';
import 'package:fitness_local_first/features/wear/data/wear_daily_repository.dart';
import 'package:fitness_local_first/features/wear/data/wear_control_repository.dart';

final wearRepositoryProvider = Provider(
  (ref) => WearRepository(ref.watch(databaseProvider)),
);
final wearReceiptsProvider = StreamProvider(
  (ref) => ref.watch(wearRepositoryProvider).watchReceipts(),
);
final wearSyncIntervalProvider = Provider((ref) => const Duration(seconds: 5));
final wearSyncProvider = NotifierProvider<WearSync, String?>(WearSync.new);

class WearSync extends Notifier<String?> {
  Timer? timer;
  bool busy = false, again = false;
  @override
  String? build() {
    final db = ref.watch(databaseProvider);
    final changes = db
        .customSelect(
          'SELECT 1',
          readsFrom: {
            db.workoutRoutines,
            db.routineExercises,
            db.workoutSessions,
            db.workoutSets,
            db.mealMenus,
            db.foods,
            db.mealEntries,
            db.waterEntries,
            db.bodyMeasurements,
            db.sleepEntries,
            db.healthRecords,
            db.localMetadata,
            db.wearReceipts,
          },
        )
        .watch()
        .listen((_) => sync());
    timer = Timer.periodic(ref.watch(wearSyncIntervalProvider), (_) => sync());
    ref.onDispose(() {
      timer?.cancel();
      changes.cancel();
    });
    return null;
  }

  Future<void> sync() async {
    if (busy) {
      again = true;
      return;
    }
    busy = true;
    try {
      final repo = ref.read(wearRepositoryProvider),
          bridge = ref.read(watchBridgeProvider);
      final payload = await repo.catalog();
      if (utf8.encode(payload).length > 90000) {
        throw const AppFailure(
          'Tu catálogo supera el límite de transferencia del reloj (90 KB).',
        );
      }
      await bridge.publishCatalog(
        payload,
        sha256.convert(utf8.encode(payload)).toString(),
      );
      var pendingErrors = 0;
      for (final transfer in await bridge.sessions()) {
        try {
          final incoming = jsonDecode(transfer['payloadJson'] as String) as Map;
          if (incoming['kind'] == 'control') {
            final id = incoming['id'] as String;
            if (transfer['path'] != null &&
                transfer['path'] != '/fitness/v2/session/$id') {
              WearSnapshot.invalid();
            }
            final status =
                await WearControlRepository(ref.read(databaseProvider))
                    .acceptRequest(
                      transfer['payloadJson'] as String,
                      transfer['sha256'] as String,
                    );
            if (status == 'applied') {
              await ref
                  .read(runTrackerProvider.notifier)
                  .relinquish(incoming['activityId'] as String);
            }
            await bridge.ackSession(
              id,
              1,
              transfer['sha256'] as String,
              status,
            );
            continue;
          }
          if (incoming['kind'] == 'daily') {
            final record = WearDailyRecord(
              transfer['payloadJson'] as String,
              transfer['sha256'] as String,
            );
            if (transfer['path'] != null &&
                transfer['path'] != '/fitness/v2/session/${record.id}') {
              WearDailyRecord.invalid();
            }
            final status = await WearDailyRepository(ref.read(databaseProvider))
                .accept(record);
            await bridge.ackSession(record.id, 1, record.hash, status);
            continue;
          }
          final snapshot = WearSnapshot(
            transfer['payloadJson'] as String,
            transfer['sha256'] as String,
          );
          if (transfer['path'] != null &&
              transfer['path'] != '/fitness/v2/session/${snapshot.id}') {
            WearSnapshot.invalid();
          }
          final ownedBefore = await WearControlRepository(
            ref.read(databaseProvider),
          ).owner(snapshot.id);
          final status = await repo.accept(snapshot);
          if (status == 'applied' &&
              snapshot.kind == 'run' &&
              ownedBefore['owner'] == 'watch' &&
              snapshot.session['owner'] == 'phone') {
            await ref.read(runTrackerProvider.notifier).receive(snapshot.id);
          }
          if (status != null) {
            await bridge.ackSession(
              snapshot.id,
              snapshot.revision,
              snapshot.hash,
              status,
            );
          }
        } catch (_) {
          pendingErrors++;
        }
      }
      // Also recover pulses recorded while the phone was absent.
      await ref.read(pulseSyncProvider.notifier).pull();
      if (ref.mounted) state = pendingErrors == 0 ? null : 'Hay envíos pendientes del reloj. Se reintentará automáticamente; los demás registros se han guardado.';
    } catch (error) {
      if (ref.mounted) {
        state = error is AppFailure
            ? error.message
            : 'Sin conexión con el reloj. Se reintentará automáticamente.';
      }
    } finally {
      busy = false;
      if (again && ref.mounted) {
        again = false;
        Future.microtask(sync);
      }
    }
  }
}
