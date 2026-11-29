import 'dart:async';

import 'package:fitness_local_first/features/wear/application/wear_sync.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/pulse/application/providers.dart';
import 'package:fitness_local_first/features/pulse/application/pulse_sync.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';

export 'pulse_sync.dart' show pulseSyncProvider;

typedef _Target = ({bool ready, PulseActivity? activity, int? start});
final _currentActivityProvider = Provider<_Target>((ref) {
  final active = ref.watch(activeWorkoutProvider),
      run = ref.watch(runTrackerProvider);
  if (active.isLoading || (run.busy && run.run == null)) {
    return (ready: false, activity: null, start: null);
  }
  if (run.run?.status == 'running') {
    return (
      ready: true,
      activity: (kind: 'run', id: run.run!.id),
      start: run.run!.timerStartedAtMs,
    );
  }
  final id = active.value;
  if (id != null) {
    final receipts = ref.watch(wearReceiptsProvider);
    if (receipts.isLoading) return (ready: false, activity: null, start: null);
    if ((receipts.value ?? []).any((r) => r.id == id && r.state == 'applied')) {
      return (ready: true, activity: null, start: null);
    }
    final w = ref.watch(workoutProvider(id));
    if (w.isLoading) return (ready: false, activity: null, start: null);
    if (w.hasError) return (ready: false, activity: null, start: null);
    if (w.value?.timerStartedAtMs != null && !w.value!.isCompleted) {
      return (
        ready: true,
        activity: (kind: 'workout', id: id),
        start: w.value!.timerStartedAtMs,
      );
    }
  }
  if (active.hasError) return (ready: false, activity: null, start: null);
  return (ready: true, activity: null, start: null);
});

/// Serializes timer changes and preserves measurement intervals across disconnections.
class ActivityPulse extends Notifier<String?> {
  Future<void> _pending = Future.value();
  @override
  String? build() {
    ref.listen(_currentActivityProvider, (_, target) => _enqueue(target));
    Future.microtask(() {
      if (ref.mounted) _enqueue(ref.read(_currentActivityProvider));
    });
    return null;
  }

  void _enqueue(_Target target) {
    if (!target.ready) return;
    final boundary = DateTime.now().millisecondsSinceEpoch;
    _pending = _pending
        .then((_) async {
          if (!ref.mounted) return;
          final a = target.activity;
          await ref
              .read(pulseRepositoryProvider)
              .setActivity(
                a?.kind,
                a?.id,
                startedAtMs: target.start,
                boundaryAtMs: boundary,
              );
          if (!ref.mounted) return;
          state = null;
          if (a != null) {
            unawaited(ref.read(pulseSyncProvider.notifier).connect());
          } else {
            unawaited(ref.read(pulseSyncProvider.notifier).disconnect());
          }
        })
        .catchError((Object e) {
          if (ref.mounted) state = 'No se pudo preparar el registro de pulso. Reintenta la sincronización.';
        });
  }
}

final activityPulseProvider = NotifierProvider<ActivityPulse, String?>(
  ActivityPulse.new,
);
