import 'package:flutter/material.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/health.dart';
import 'package:fitness_local_first/features/health/application/health_importer.dart';
import 'package:fitness_local_first/ui/design.dart';

class HealthImportForm extends StatelessWidget {
  const HealthImportForm({
    super.key,
    required this.state,
    required this.lastJob,
    required this.start,
    required this.end,
    required this.selected,
    required this.history,
    required this.onChooseRange,
    required this.onPreset,
    required this.onCategoryChanged,
    required this.onHistoryChanged,
    required this.onImport,
    required this.onSettings,
    required this.onRefresh,
  });
  final HealthImportState state;
  final HealthImportJob? lastJob;
  final DateTime start, end;
  final Set<String> selected;
  final bool history;
  final VoidCallback onChooseRange, onImport, onSettings, onRefresh;
  final ValueChanged<int> onPreset;
  final void Function(String kind, bool selected) onCategoryChanged;
  final ValueChanged<bool> onHistoryChanged;

  @override
  Widget build(BuildContext context) {
    final access = state.access;
    final lastImport = lastJob;
    final granted = access?.grantedKinds.containsAll(selected) ?? false;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Conectar e importar',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              access == null
                  ? 'Comprobando disponibilidad…'
                  : access.available
                  ? 'Health Connect disponible'
                  : 'Health Connect no está disponible o necesita actualizarse.',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 12),
            const Text(
              'Primero: Samsung Health → Ajustes → Health Connect. Permite que Samsung comparta las categorías elegidas y abre Samsung Health para sincronizar.',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('health-range'),
              onPressed: state.busy ? null : onChooseRange,
              icon: const Icon(Icons.date_range),
              label: Text(
                '${dayLabel(dateKey(start))} ${start.year} — ${dayLabel(dateKey(DateTime(end.year, end.month, end.day - 1)))} ${end.year}',
              ),
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final days in [30, 90, 365])
                  ActionChip(
                    label: Text('$days días'),
                    onPressed: state.busy ? null : () => onPreset(days),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in healthKinds.entries)
                  FilterChip(
                    label: Text(entry.value),
                    selected: selected.contains(entry.key),
                    onSelected: state.busy
                        ? null
                        : (on) => onCategoryChanged(entry.key, on),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (access?.historyAvailable == true)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Solicitar acceso a datos antiguos'),
                subtitle: const Text(
                  'Permiso adicional para histórico de más de 30 días.',
                ),
                value: history,
                onChanged: state.busy
                    ? null
                    : (on) => onHistoryChanged(on ?? false),
              ),
            if (access?.historyGranted != true)
              const Text(
                'Sin permiso histórico, Health Connect limita el acceso a datos anteriores a los 30 días previos a la primera autorización.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            const SizedBox(height: 12),
            const Text(
              'El permiso histórico no recupera datos que Samsung nunca haya enviado a Health Connect. Puedes repetir la importación para actualizar registros sin duplicarlos.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('health-import'),
              onPressed:
                  state.busy || access?.available != true || selected.isEmpty
                  ? null
                  : onImport,
              icon: Icon(state.busy ? Icons.hourglass_top : Icons.download),
              label: Text(
                state.busy
                    ? 'Importando…'
                    : granted
                    ? 'Importar / actualizar'
                    : 'Autorizar e importar',
              ),
            ),
            TextButton.icon(
              onPressed: state.busy ? null : onSettings,
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Abrir Health Connect'),
            ),
            TextButton(
              onPressed: state.busy ? null : onRefresh,
              child: const Text('Comprobar permisos'),
            ),
            if (state.busy) const LinearProgressIndicator(),
            if (state.message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(state.message!, key: const Key('health-result')),
              ),
            if (!state.busy && lastImport != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  lastImport.state == 'interrupted'
                      ? 'La última importación quedó interrumpida. Reintenta; el histórico anterior está conservado.'
                      : 'Última importación: ${dayLabel(dateKey(DateTime.fromMillisecondsSinceEpoch(lastImport.startedAtMs)))}. Consulta otro período para ver sus datos.',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
