import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/features/pulse/application/providers.dart';
import 'package:fitness_local_first/platform/watch_bridge.dart';

final watchBridgeProvider = Provider((ref) => const WatchBridge());
final pulseSyncProvider = NotifierProvider<PulseSync, String?>(PulseSync.new);

class PulseSync extends Notifier<String?> {
  Timer? timer;
  bool busy = false;
  @override
  String? build() {
    ref.onDispose(() => timer?.cancel());
    return null;
  }

  Future<void> connect() async {
    timer ??= Timer.periodic(const Duration(seconds: 5), (_) => pull());
    await pull();
  }

  Future<void> disconnect() async {
    timer?.cancel();
    timer = null;
    await pull();
  }

  Future<void> pull() async {
    if (busy) return;
    busy = true;
    try {
      final bridge = ref.read(watchBridgeProvider);
      final items = await bridge.pending();
      if (!ref.mounted) return;
      await ref.read(pulseRepositoryProvider).importPulse(items);
      await bridge.acknowledge(items);
      if (ref.mounted) {
        state = items.isEmpty
            ? 'Esperando lecturas. Inicia una actividad en Ritmo del Watch.'
            : 'Lecturas del reloj guardadas.';
      }
    } catch (e) {
      if (ref.mounted) state = 'No se pudo conectar al reloj. Comprueba el vínculo con este teléfono.';
    } finally {
      busy = false;
    }
  }
}
