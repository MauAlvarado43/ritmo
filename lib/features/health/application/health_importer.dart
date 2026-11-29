import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/domain/health_access.dart';
import 'package:fitness_local_first/features/health/application/providers.dart';
import 'package:fitness_local_first/features/health/domain/import_summary.dart';

class HealthImportState {
  const HealthImportState({
    this.access,
    this.busy = false,
    this.message,
    this.summary,
  });
  final HealthAccess? access;
  final bool busy;
  final String? message;
  final HealthImportSummary? summary;
}

class HealthImporter extends Notifier<HealthImportState> {
  late Future<void> _ready;
  @override
  HealthImportState build() {
    _ready = Future.microtask(() async {
      try {
        await ref.read(healthRepositoryProvider).recover();
        await refresh();
      } catch (_) {
        if (ref.mounted) {
          state = const HealthImportState(
            message: 'No se pudo abrir la importación. Reintenta.',
          );
        }
      }
    });
    return const HealthImportState(busy: true);
  }

  Future<void> refresh() async {
    try {
      final access = await ref.read(healthSourceProvider).status();
      if (ref.mounted) state = HealthImportState(access: access);
    } catch (_) {
      if (ref.mounted) {
        state = const HealthImportState(
          message: 'No se pudo comprobar Health Connect. Usa un dispositivo Android compatible.',
        );
      }
    }
  }

  Future<void> import(
    DateTime start,
    DateTime endExclusive,
    Set<String> kinds, {
    required bool history,
    bool requestPermissions = true,
  }) async {
    if (state.busy) return;
    if (start.compareTo(endExclusive) >= 0 ||
        kinds.isEmpty ||
        !kinds.every(healthKinds.containsKey)) {
      state = HealthImportState(
        access: state.access,
        message: 'Elige fechas válidas y al menos una categoría.',
      );
      return;
    }
    state = HealthImportState(
      access: state.access,
      busy: true,
      message: 'Comprobando permisos…',
    );
    final source = ref.read(healthSourceProvider),
        repo = ref.read(healthRepositoryProvider);
    String? jobId;
    HealthAccess? access = state.access;
    try {
      access = await source.status();
      if (!access.available) {
        throw const AppFailure(
          'Health Connect no está disponible. Instálalo o actualízalo desde los ajustes de Android.',
        );
      }
      if (requestPermissions &&
          (!access.grantedKinds.containsAll(kinds) ||
              (history && access.historyAvailable && !access.historyGranted))) {
        access = await source.authorize(kinds, history: history);
      }
      final allowed = kinds.intersection(access.grantedKinds);
      if (allowed.isEmpty) {
        throw const AppFailure(
          'No autorizaste las categorías elegidas. Tus datos locales siguen disponibles.',
        );
      }
      jobId = await repo.begin(start, endExclusive, allowed);
      var loaded = 0;
      for (final kind in allowed) {
        String? token;
        final seen = <String>{};
        do {
          if (ref.mounted) {
            state = HealthImportState(
              access: access,
              busy: true,
              message: '${healthKinds[kind]} · $loaded registros leídos…',
            );
          }
          final page = await source.readPage(kind, start, endExclusive, token);
          if (page.records.any((r) => r['kind'] != kind)) {
            throw const AppFailure(
              'La fuente devolvió una categoría distinta de la solicitada.',
            );
          }
          await repo.stage(jobId, page.records);
          loaded += page.records.length;
          token = page.nextPageToken;
          if (token != null && !seen.add(token)) {
            throw const AppFailure(
              'La lectura paginada se interrumpió. Reintenta el período.',
            );
          }
        } while (token != null);
      }
      // A revoked permission must not turn a partially-authorized scan into success.
      final finalAccess = await source.status();
      if (!finalAccess.grantedKinds.containsAll(allowed) ||
          (access.historyGranted && !finalAccess.historyGranted)) {
        throw const AppFailure(
          'Cambiaste permisos durante la importación. Reintenta para aplicar los datos.',
        );
      }
      final summary = await repo.finish(jobId);
      final denied = kinds
          .difference(allowed)
          .map((k) => healthKinds[k])
          .join(', ');
      if (ref.mounted) {
        state = HealthImportState(
          access: finalAccess,
          summary: summary,
          message:
              '${summary.added} nuevos · ${summary.updated} actualizados · ${summary.unchanged} sin cambios.'
              '${denied.isEmpty ? '' : ' Sin permiso: $denied.'}'
              '${history && !finalAccess.historyGranted ? ' No se autorizó acceso histórico; Health Connect limita los datos antiguos.' : ''}'
              '${summary.stale > 0 ? ' ${summary.stale} versiones antiguas ignoradas.' : ''}'
              '${summary.added + summary.updated + summary.unchanged == 0 ? ' Samsung Health no compartió registros para este período/categorías.' : ''}',
        );
      }
    } catch (e) {
      final message = e is AppFailure
          ? e.message
          : e is PlatformException && e.message != null
          ? e.message!
          : 'La importación se interrumpió. Reintenta con Ritmo en primer plano; se conservó el histórico anterior.';
      if (jobId != null) {
        await repo.interrupt(jobId, message);
      }
      if (ref.mounted) {
        state = HealthImportState(access: access, message: message);
      }
    }
  }

  /// Foreground-only check: never asks for new permissions or reads other categories.
  Future<String> checkSleep(DateTime now) async {
    await _ready;
    if (!ref.mounted) return 'Comprobación cancelada.';
    if (state.busy) {
      return 'Hay otra importación en curso. Reintenta al terminar.';
    }
    try {
      final access = await ref.read(healthSourceProvider).status();
      if (!access.available) {
        return 'Health Connect no está disponible en este dispositivo.';
      }
      if (!access.grantedKinds.contains('sleep')) {
        return 'Autoriza Sueño en Health Connect para importar novedades al abrir Ritmo.';
      }
      await import(
        now.subtract(const Duration(days: 28)),
        now,
        {'sleep'},
        history: false,
        requestPermissions: false,
      );
      return state.message ?? 'No se pudo comprobar el sueño.';
    } catch (_) {
      return 'No se pudo comprobar el sueño. Tus registros siguen disponibles; puedes reintentar.';
    }
  }
}

final healthImporterProvider =
    NotifierProvider<HealthImporter, HealthImportState>(HealthImporter.new);
