import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/running/application/providers.dart';

class RunTrackerState {
  const RunTrackerState({
    this.run,
    this.message,
    this.busy = false,
    this.accuracy,
  });
  final RunSession? run;
  final String? message;
  final bool busy;
  final double? accuracy;
}

final runTrackerProvider = NotifierProvider<RunTracker, RunTrackerState>(
  RunTracker.new,
);

class RunTracker extends Notifier<RunTrackerState> {
  StreamSubscription<GpsFix>? subscription;
  Timer? checkpointTimer;
  GpsFix? anchor;
  late Future<void> recovered;
  Future<void> pendingFix = Future.value();
  @override
  RunTrackerState build() {
    ref.onDispose(() {
      subscription?.cancel();
      checkpointTimer?.cancel();
    });
    recovered = Future.microtask(_recover);
    return const RunTrackerState(busy: true);
  }

  Future<void> _recover() async {
    try {
      final repo = ref.read(runningRepositoryProvider);
      var run = await repo.activeRun();
      if (run?.status == 'running') {
        run = await repo.pauseRun(run!.id, recovery: true);
      }
      if (ref.mounted) {
        state = RunTrackerState(
          run: run,
          message: run == null
              ? null
              : 'Carrera recuperada en pausa. Reanuda cuando estés listo.',
        );
      }
    } catch (_) {
      if (ref.mounted) {
        state = const RunTrackerState(
          message: 'No se pudo recuperar la carrera. Revisa el almacenamiento.',
        );
      }
    }
  }

  Future<void> play() async {
    if (state.busy || state.run?.status == 'running') return;
    final prior = state;
    state = RunTrackerState(run: prior.run, busy: true);
    try {
      await ref.read(gpsSourceProvider).authorize();
      final repo = ref.read(runningRepositoryProvider);
      final run = prior.run == null
          ? await repo.startGps()
          : await repo.resumeRun(prior.run!.id);
      if (!ref.mounted) return;
      state = RunTrackerState(run: run, message: 'Buscando señal GPS…');
      final tracked = await repo.usePhoneGps(run.id);
      state = RunTrackerState(run: tracked, message: 'Buscando señal GPS…');
      _attach(tracked);
    } catch (e) {
      if (ref.mounted) {
        state = RunTrackerState(
          run: prior.run,
          message: e is AppFailure ? e.message : 'No se pudo iniciar el GPS.',
        );
      }
    }
  }

  void _attach(RunSession run) {
    final repo = ref.read(runningRepositoryProvider);
    anchor = null;
    subscription = ref
        .read(gpsSourceProvider)
        .fixes()
        .listen(
          (fix) {
            pendingFix = pendingFix.then((_) => _fix(fix, run.id)).catchError((
              Object e,
            ) {
              if (ref.mounted) {
                state = RunTrackerState(
                  run: state.run,
                  message: 'No se pudo guardar el punto GPS. Pausa y revisa el almacenamiento.',
                );
              }
            });
          },
          onError: (Object e) {
            if (ref.mounted) {
              state = RunTrackerState(
                run: state.run,
                message: 'Se perdió la señal o el permiso GPS. La distancia puede estar incompleta.',
              );
            }
          },
        );
    checkpointTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      repo.checkpoint(run.id).catchError((Object e) {
        if (ref.mounted) {
          state = RunTrackerState(
            run: state.run,
            message: 'No se pudo guardar el checkpoint.',
          );
        }
      });
    });
  }

  Future<void> relinquish(String id) async {
    await recovered;
    if (state.run?.id != id) return;
    await subscription?.cancel();
    subscription = null;
    checkpointTimer?.cancel();
    checkpointTimer = null;
    await pendingFix;
    anchor = null;
    if (ref.mounted) {
      state = const RunTrackerState(message: 'Carrera en el reloj.');
    }
  }

  Future<void> receive(String id) async {
    await recovered;
    final repo = ref.read(runningRepositoryProvider);
    var run = await repo.getRun(id);
    if (run.status == 'completed' || run.deletedAtMs != null) return;
    if (state.run?.id == id && subscription != null) return;
    if (!ref.mounted) return;
    state = RunTrackerState(run: run, busy: true);
    try {
      if (run.status == 'running') {
        await ref.read(gpsSourceProvider).authorize();
        if (!ref.mounted) return;
        run = await repo.usePhoneGps(id);
        _attach(run);
      }
      state = RunTrackerState(
        run: run,
        message: run.status == 'running'
            ? 'Carrera recibida · buscando GPS…'
            : 'Carrera recibida en pausa.',
      );
    } catch (_) {
      final paused = await repo.pauseRun(id);
      if (ref.mounted) {
        state = RunTrackerState(
          run: paused,
          message: 'Carrera recibida en pausa. Activa el permiso GPS para continuar.',
        );
      }
    }
  }

  Future<void> _fix(GpsFix fix, String runId) async {
    if (!ref.mounted ||
        state.run?.status != 'running' ||
        state.run?.id != runId) {
      return;
    }
    final delta = acceptedGpsDelta(anchor, fix);
    if (delta == null) {
      if (!fix.valid) {
        state = RunTrackerState(
          run: state.run,
          message: 'Precisión GPS insuficiente. Busca cielo abierto.',
          accuracy: fix.accuracy,
        );
      }
      return;
    }
    final run = await ref
        .read(runningRepositoryProvider)
        .recordFix(state.run!.id, fix, delta);
    anchor = fix;
    if (ref.mounted) {
      state = RunTrackerState(
        run: run,
        busy: state.busy,
        message: 'GPS activo · distancia aproximada',
        accuracy: fix.accuracy,
      );
    }
  }

  Future<void> pause() async {
    if (state.busy || state.run == null) return;
    state = RunTrackerState(run: state.run, busy: true);
    try {
      await subscription?.cancel();
      subscription = null;
      checkpointTimer?.cancel();
      checkpointTimer = null;
      await pendingFix;
      final run = await ref
          .read(runningRepositoryProvider)
          .pauseRun(state.run!.id);
      anchor = null;
      if (ref.mounted) {
        state = RunTrackerState(
          run: run,
          message: 'En pausa. No se está midiendo recorrido.',
        );
      }
    } catch (e) {
      if (ref.mounted) {
        state = RunTrackerState(
          run: state.run,
          message: 'No se pudo guardar la pausa.',
        );
      }
      rethrow;
    }
  }

  Future<void> finish() async {
    if (state.run == null || state.busy) return;
    await pause();
    state = RunTrackerState(run: state.run, busy: true);
    try {
      await ref.read(runningRepositoryProvider).finishRun(state.run!.id);
      if (ref.mounted) {
        state = const RunTrackerState(
          message: 'Carrera guardada en tu historial.',
        );
      }
    } catch (e) {
      if (ref.mounted) {
        state = RunTrackerState(
          run: state.run,
          message: 'No se pudo finalizar la carrera.',
        );
      }
      rethrow;
    }
  }

  Future<void> remove(String id) async {
    if (state.busy) {
      throw const AppFailure(
        'Espera a que termine la operación de la carrera.',
      );
    }
    if (state.run?.id != id) {
      await ref.read(runningRepositoryProvider).remove(id);
      return;
    }
    final prior = state;
    state = RunTrackerState(run: prior.run, busy: true);
    try {
      await subscription?.cancel();
      subscription = null;
      checkpointTimer?.cancel();
      checkpointTimer = null;
      await pendingFix;
      await ref.read(runningRepositoryProvider).remove(id);
      anchor = null;
      if (ref.mounted) {
        state = const RunTrackerState(message: 'Carrera eliminada.');
      }
    } catch (_) {
      // GPS has stopped even if persistence fails; keep the record recoverable.
      try {
        final run = await ref.read(runningRepositoryProvider).pauseRun(id);
        if (ref.mounted) {
          state = RunTrackerState(
            run: run,
            message: 'No se pudo eliminar la carrera.',
          );
        }
      } catch (_) {
        if (ref.mounted) {
          state = RunTrackerState(
            run: prior.run,
            message: 'No se pudo eliminar la carrera.',
          );
        }
      }
      rethrow;
    }
  }
}
