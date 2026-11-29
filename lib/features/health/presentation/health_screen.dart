import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/features/health/application/health_importer.dart';
import 'package:fitness_local_first/features/health/application/providers.dart';
import 'package:fitness_local_first/features/health/presentation/widgets/health_dashboard_section.dart';
import 'package:fitness_local_first/features/health/presentation/widgets/health_import_form.dart';
import 'package:fitness_local_first/features/health/presentation/widgets/health_record_tile.dart';
import 'package:fitness_local_first/ui/design.dart';

class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key, this.initialKinds});
  final Set<String>? initialKinds;
  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen>
    with WidgetsBindingObserver {
  late DateTime start, end;
  late final selected = Set<String>.of(
    widget.initialKinds ?? {'steps', 'exercise', 'weight', 'heart', 'sleep'},
  );
  bool history = true;
  String metric = 'steps';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final now = DateTime.now();
    end = DateTime(now.year, now.month, now.day + 1);
    start = DateTime(now.year, now.month, now.day - 89);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        !ref.read(healthImporterProvider).busy) {
      ref.read(healthImporterProvider.notifier).refresh();
    }
  }

  Future<void> chooseRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: start,
        end: DateTime(end.year, end.month, end.day - 1),
      ),
      helpText: 'Período del histórico',
      saveText: 'Elegir período',
    );
    if (range != null && mounted) {
      setState(() {
        start = range.start;
        end = DateTime(range.end.year, range.end.month, range.end.day + 1);
      });
    }
  }

  void choosePreset(int days) {
    final now = DateTime.now();
    setState(() {
      end = DateTime(now.year, now.month, now.day + 1);
      start = DateTime(now.year, now.month, now.day - days + 1);
    });
  }

  Future<void> import() => ref
      .read(healthImporterProvider.notifier)
      .import(
        start,
        end,
        Set.of(selected),
        history:
            history &&
            start.isBefore(DateTime.now().subtract(const Duration(days: 30))),
      );

  Future<void> openSettings() async {
    try {
      await ref.read(healthSourceProvider).openSettings();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Busca Health Connect en los ajustes de Android.'),
          ),
        );
      }
    }
  }

  Future<void> clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Borrar copias importadas'),
        content: const Text(
          'Se borrará todo el histórico importado de Samsung Health en Ritmo. Tus registros manuales y los datos originales de Samsung Health permanecerán disponibles.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar copias'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(healthRepositoryProvider).clearCopies();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudieron borrar las copias. Reintenta.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(healthImporterProvider);
    final window = (start: start, end: end);
    final dashboard = ref.watch(healthDashboardProvider(window));
    final recent = ref.watch(healthRecentProvider(window));
    final lastJob = ref.watch(healthLastJobProvider).value;
    return AppFrame(
      index: 0,
      title: 'Samsung Health',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Tu historia, contigo.',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          const Text(
            'Importa los datos que Samsung Health haya compartido con Health Connect. Se guardan en este teléfono y conservan su origen.',
            style: TextStyle(color: muted, height: 1.5),
          ),
          const SizedBox(height: 16),
          HealthImportForm(
            state: state,
            lastJob: lastJob,
            start: start,
            end: end,
            selected: selected,
            history: history,
            onChooseRange: chooseRange,
            onPreset: choosePreset,
            onCategoryChanged: (kind, included) => setState(() {
              if (included) {
                selected.add(kind);
              } else {
                selected.remove(kind);
              }
            }),
            onHistoryChanged: (value) => setState(() => history = value),
            onImport: import,
            onSettings: openSettings,
            onRefresh: () =>
                ref.read(healthImporterProvider.notifier).refresh(),
          ),
          const SectionTitle('Histórico importado'),
          dashboard.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('No se pudo leer el histórico local.'),
            data: (d) => HealthDashboardSection(
              dashboard: d,
              metric: metric,
              onMetricChanged: (value) => setState(() => metric = value),
            ),
          ),
          recent.when(
            loading: () => const SizedBox(),
            error: (_, _) => const SizedBox(),
            data: (records) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (records.isNotEmpty)
                  const SectionTitle('Registros recientes'),
                for (final record in records) HealthRecordTile(record),
                if (records.length == 100)
                  const Text(
                    'Se muestran los últimos 100 registros del período. Las gráficas incluyen todos los importados.',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Esta es una copia local: las eliminaciones posteriores en Samsung no borran automáticamente registros de Ritmo. Puedes revocar permisos en Health Connect o borrar aquí todas las copias importadas.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          TextButton.icon(
            onPressed: state.busy ? null : clear,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Borrar copias importadas'),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
