import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../data/live.dart';
import '../data/store/store.dart';
import '../ui/theme/skin.dart';
import '../ui/widgets/feedback.dart';
import '../ui/widgets/link_button.dart';
import '../ui/widgets/rows.dart';
import '../ui/widgets/section_title.dart';
import '../ui/widgets/sheets.dart';
import 'backup.dart';
import 'prepare.dart';
import 'reminders.dart';

/// What only Ritmo has: its color, the reminders and the backup, since there is no account that keeps the data.
class LocalSettings extends StatelessWidget {
  const LocalSettings({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(height: 14),
      _ColorRow(),
      SectionTitle('Recordatorios'),
      _ReminderRow(Reminder.workout),
      _ReminderRow(Reminder.food),
      _ReminderRow(Reminder.water),
      _ReminderRow(Reminder.weight),
      SectionTitle('Tus datos'),
      _BackupRows(),
      _ImportRows(),
      SizedBox(height: 8),
    ],
  );
}

class _ColorRow extends LiveWidget {
  const _ColorRow();
  static const _colors = [
    '#7446C7',
    '#1F5FBF',
    '#0C6E6E',
    '#1E7A4C',
    '#D9531E',
    '#C8202B',
    '#F2C200',
    '#15171A',
  ];

  @override
  Widget build(BuildContext context) {
    final chosen = store.value<String>('color') ?? _colors.first;
    return Row(
      children: [
        const Expanded(child: Text('Color')),
        for (final color in _colors) _dot(context, color, on: color == chosen),
      ],
    );
  }

  Widget _dot(BuildContext context, String color, {required bool on}) => Semantics(
    button: true,
    selected: on,
    label: 'Color $color',
    child: InkWell(
      onTap: () => store.set('color', color),
      customBorder: const CircleBorder(),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF000000 | int.parse(color.substring(1), radix: 16)),
            border: Border.all(color: on ? context.skin.ink : context.skin.line, width: on ? 3 : 1),
          ),
        ),
      ),
    ),
  );
}

class _ReminderRow extends LiveWidget {
  const _ReminderRow(this.reminder);
  final Reminder reminder;

  Future<void> _turn(BuildContext context, bool on) async {
    if (await reminder.turn(on: on) || !context.mounted) return;
    toast(context, 'Permite las notificaciones de Ritmo en los ajustes del celular.', bad: true);
  }

  @override
  Widget build(BuildContext context) {
    final at = TimeOfDay(hour: reminder.minute ~/ 60, minute: reminder.minute % 60);
    return ListRow(
      child: Row(
        children: [
          Expanded(child: Text(reminder.label)),
          LinkButton(at.format(context), Icons.schedule, () async {
            final time = await showTimePicker(context: context, initialTime: at);
            if (time != null) await reminder.move(time.hour * 60 + time.minute);
          }),
          Switch(value: reminder.on, onChanged: (on) => _turn(context, on)),
        ],
      ),
    );
  }
}

class _BackupRows extends LiveWidget {
  const _BackupRows();

  Future<void> _restore(BuildContext context) async {
    final picked = await FilePicker.pickFiles(type: FileType.any), path = picked.firstOrNull?.path;
    if (path == null || !context.mounted) return;
    final sure = await confirm(
      context,
      title: '¿Restaurar este respaldo?',
      text: 'Lo que tienes ahora se junta con lo del respaldo. Si algo está en los dos, queda la versión del respaldo.',
      action: 'Restaurar',
      icon: Icons.settings_backup_restore,
    );
    if (!sure || !context.mounted) return;
    await attempt(context, () => restoreFrom(File(path)), done: 'Respaldo restaurado');
  }

  @override
  Widget build(BuildContext context) {
    final last = store.value('backup_at');
    return Column(
      children: [
        DetailRow(
          'Respaldar',
          last == null ? 'Nunca' : ago(at(last)),
          onTap: () => attempt(context, shareBackup),
        ),
        DetailRow('Restaurar un respaldo', '', onTap: () => _restore(context)),
      ],
    );
  }
}

/// What came from the previous version, or that it could not be brought.
class _ImportRows extends LiveWidget {
  const _ImportRows();

  Future<void> _again() async {
    await prepareLocal();
    if (store.value('prepared') != true) throw Exception();
  }

  void _show(BuildContext context, Map brought) => showSheet<void>(
    context,
    title: 'Traído de la versión anterior',
    builder: (_) => Column(
      children: [
        for (final MapEntry(key: name, value: count) in brought.entries)
          DetailRow('$name'[0].toUpperCase() + '$name'.substring(1), number(count as num)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final brought = store.value<Map>('imported');
    final failed = store.value('import_problem') != null && store.value('prepared') != true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (brought != null && brought.isNotEmpty)
          DetailRow(
            'Traído de la versión anterior',
            '${number((brought['entrenamientos'] ?? 0) as num)} entrenamientos',
            onTap: () => _show(context, brought),
          ),
        if (failed) ...[
          const SizedBox(height: 12),
          Text(
            'No pudimos traer los datos de la versión anterior. Siguen guardados en el celular.',
            style: TextStyle(color: context.skin.danger),
          ),
          LinkButton(
            'Intentar otra vez',
            Icons.refresh,
            () => attempt(context, _again, done: 'Listo'),
          ),
        ],
      ],
    );
  }
}
