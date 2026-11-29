import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/features/health/application/health_importer.dart';

class SleepSync extends Notifier<String?> {
  DateTime? _lastAttempt;
  bool _busy = false;
  @override
  String? build() => null;
  Future<void> check({bool force = false}) async {
    final now = DateTime.now();
    if (_busy ||
        (!force &&
            _lastAttempt != null &&
            now.difference(_lastAttempt!).inSeconds < 60)) {
      return;
    }
    _busy = true;
    _lastAttempt = now;
    state = 'Buscando novedades de sueño…';
    try {
      final message = await ref
          .read(healthImporterProvider.notifier)
          .checkSleep(now);
      if (ref.mounted) state = message;
    } finally {
      _busy = false;
    }
  }
}

final sleepSyncProvider = NotifierProvider<SleepSync, String?>(SleepSync.new);
