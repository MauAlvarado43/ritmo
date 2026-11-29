import 'package:flutter/material.dart';
import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/measurements.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/settings/domain/personal_settings.dart';
import 'package:fitness_local_first/ui/async_action.dart';
import 'package:fitness_local_first/ui/design.dart';
import 'package:fitness_local_first/features/wear/presentation/wear_sync_card.dart';
import 'package:fitness_local_first/ui/destination_card.dart';
import 'package:fitness_local_first/features/settings/presentation/widgets/app_version_tile.dart';

class SettingsForm extends StatefulWidget {
  const SettingsForm({super.key, required this.settings, required this.onSave});
  final PersonalSettings settings;
  final Future<void> Function(PersonalSettings) onSave;
  @override
  State<SettingsForm> createState() => _SettingsFormState();
}

class _SettingsFormState extends State<SettingsForm> {
  final name = TextEditingController(),
      goal = TextEditingController(),
      height = TextEditingController(),
      weekly = TextEditingController(),
      kcal = TextEditingController(),
      sleep = TextEditingController();
  late String focus;
  late int days;
  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    final s = widget.settings;
    name.text = s.name;
    goal.text = s.goal;
    height.text = s.heightMm == null ? '' : cmLabel(s.heightMm!);
    weekly.text = s.weeklyWorkouts?.toString() ?? '';
    kcal.text = s.dailyKcal?.toString() ?? '';
    sleep.text = s.sleepTargetMinutes == null
        ? ''
        : '${s.sleepTargetMinutes! ~/ 60}';
    focus = s.defaultFocus;
    days = s.statsDays;
  }

  @override
  void dispose() {
    for (final c in [name, goal, height, weekly, kcal, sleep]) {
      c.dispose();
    }
    super.dispose();
  }

  int? number(TextEditingController c) {
    if (c.text.trim().isEmpty) return null;
    final value = int.tryParse(c.text.trim());
    if (value == null) {
      throw const AppFailure('Escribe números enteros en las metas.');
    }
    return value;
  }

  Future<void> save() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final hours = number(sleep);
      await widget.onSave(
        PersonalSettings(
          name: name.text,
          goal: goal.text,
          heightMm: height.text.trim().isEmpty ? null : parseCmMm(height.text),
          weeklyWorkouts: number(weekly),
          dailyKcal: number(kcal),
          sleepTargetMinutes: hours == null ? null : hours * 60,
          defaultFocus: focus,
          statsDays: days,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil y ajustes guardados.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = errorMessage(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(
    String label,
    TextEditingController controller,
    String key, {
    int? maxLength,
    bool numeric = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      key: Key(key),
      controller: controller,
      enabled: !busy,
      maxLength: maxLength,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const CircleAvatar(
                radius: 34,
                backgroundColor: surface,
                child: Icon(Icons.person_outline, size: 36, color: primary),
              ),
              const SizedBox(height: 16),
              Text(
                'Tu ritmo, tus metas.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Completa solo lo que quieras. Las metas las eliges tú y se guardan en este teléfono.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
              const SectionTitle('Mi perfil'),
              field('Nombre', name, 'profile-name', maxLength: 100),
              field('Mi objetivo', goal, 'profile-goal', maxLength: 500),
              field('Altura (cm)', height, 'profile-height', numeric: true),
              const SectionTitle('Mis metas'),
              field(
                'Sesiones de entrenamiento por semana',
                weekly,
                'profile-weekly',
                numeric: true,
              ),
              field('Meta diaria de kcal', kcal, 'profile-kcal', numeric: true),
              field(
                'Meta de sueño (horas por noche)',
                sleep,
                'profile-sleep',
                numeric: true,
              ),
              const SectionTitle('Preferencias'),
              DropdownButtonFormField<String>(
                key: const Key('settings-focus'),
                initialValue: focus,
                decoration: const InputDecoration(
                  labelText: 'Enfoque sugerido al entrenar',
                ),
                items: [
                  for (final g in muscleGroups)
                    DropdownMenuItem(value: g, child: Text(g)),
                ],
                onChanged: busy ? null : (v) => setState(() => focus = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                key: const Key('settings-days'),
                initialValue: days,
                decoration: const InputDecoration(
                  labelText: 'Período inicial de progreso',
                ),
                items: [
                  for (final d in [7, 30, 90])
                    DropdownMenuItem(value: d, child: Text('$d días')),
                ],
                onChanged: busy ? null : (v) => setState(() => days = v!),
              ),
              const SizedBox(height: 12),
              const Text(
                'Cargas en lb · distancias en km · peso corporal en kg · medidas en cm.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SectionTitle('Mis datos'),
              const DestinationCard(
                key: Key('open-reminders'),
                title: 'Recordatorios',
                subtitle: 'Comida, agua, entrenamiento y pesaje',
                icon: Icons.notifications_active_outlined,
                route: '/settings/reminders',
              ),
              const DestinationCard(
                title: 'Peso y medidas',
                subtitle: 'Registrar y consultar por fecha',
                icon: Icons.monitor_weight_outlined,
                route: '/body',
              ),
              const DestinationCard(
                title: 'Sueño',
                subtitle: 'Tus noches y tu histórico',
                icon: Icons.bedtime_outlined,
                route: '/sleep',
              ),
              const DestinationCard(
                title: 'Samsung Health',
                subtitle: 'Importar datos con Health Connect',
                icon: Icons.favorite_outline,
                route: '/health/import',
              ),
              const SizedBox(height: 20),
              const Text(
                'Tu perfil es local. Health Connect solo se lee con tus permisos; el sueño autorizado se actualiza al abrir o volver a la app.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 16),
              const WearSyncCard(),
              const SizedBox(height: 16),
              const AppVersionTile(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
              FilledButton.icon(
                key: const Key('save-settings'),
                onPressed: busy ? null : save,
                icon: const Icon(Icons.check),
                label: Text(busy ? 'Guardando…' : 'Guardar perfil y ajustes'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
