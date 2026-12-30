import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../domain/strength.dart';
import '../../ui/body/body_map.dart';
import '../../ui/charts/chart.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/surface_card.dart';
import '../routines/routine_editor.dart';
import '../routines/routine_item.dart';
import 'exercise_form.dart';
import 'exercise_tile.dart';

class ExerciseScreen extends LiveWidget {
  const ExerciseScreen(this.exercise, {super.key});
  final Doc exercise;
  @override
  Widget build(BuildContext context) {
    final e = store.exercise('${exercise['id']}') ?? exercise,
        k = context.skin,
        mine = e['owner_id'] == store.myId && e['scope'] != 'general',
        lift = strength(store.list('sets').where((s) => s['exercise_id'] == e['id'])).firstOrNull,
        helps = e['secondary'] as List? ?? [],
        steps = e['steps'] as List? ?? [];
    return Screen(
      title: '${e['name']}',
      actions: [
        if (mine)
          MoreMenu([
            MenuAction(Icons.edit_outlined, 'Editar', () => push(context, ExerciseForm(of: e))),
            MenuAction(Icons.delete_outline, 'Eliminar ejercicio', () async {
              if (await confirm(
                    context,
                    title: '¿Eliminar ${e['name']}?',
                    text: 'Se queda en las rutinas que ya lo tienen, pero no se podrá agregar a otras.',
                    action: 'Eliminar ejercicio',
                  ) &&
                  context.mounted) {
                Navigator.pop(context);
                await store.removeExercise(e['id']);
              }
            }, danger: true),
          ]),
      ],
      bottom: store.asCoach
          ? null
          : AppButton('Agregar a una rutina', Icons.playlist_add, () => _add(context, e)),
      children: [
        if (ExerciseMedia.has(e)) ExerciseMedia(e, play: true),
        if (e['media_status'] == 'processing' && e['file'] == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('El video se está preparando.', style: TextStyle(color: k.muted)),
          ),
        const SizedBox(height: 12),
        Text(
          [
            e['equipment'],
            if (e['level'] != null) levels[e['level']],
            ?exerciseOrigin(e),
          ].where((x) => '$x'.isNotEmpty).join(' · '),
          style: TextStyle(color: k.muted),
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          child: Row(
            children: [
              SizedBox(
                width: 130,
                child: BodyPair(levelsOf(e), sex: store.user['sex'] ?? 'm', width: 130),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendDot(k.accent, 'Principal'),
                    Text(muscleNames(e['muscles'] as List), style: TextStyle(color: k.muted)),
                    if (helps.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _LegendDot(k.mix(.34), 'También trabaja'),
                      Text(muscleNames(helps), style: TextStyle(color: k.muted)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if ('${e['description'] ?? ''}'.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 16), child: Text('${e['description']}')),
        if (steps.isNotEmpty) ...[
          const SectionTitle('Técnica'),
          for (final (i, s) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 26,
                    child: Text('${i + 1}.', style: TextStyle(color: k.muted)),
                  ),
                  Expanded(child: Text('$s')),
                ],
              ),
            ),
        ],
        if (lift != null) ...[
          SectionTitle(lift.gain > 0 ? '${number(lift.gain)} lb más que al inicio' : 'Tu fuerza'),
          Chart(
            [for (final (d, v) in lift.points) ChartPoint(shortDate(d), v.roundToDouble())],
            line: true,
            label: 'Máximo estimado',
            format: (v) => '${number(v)} lb',
          ),
          Text(
            'Máximo estimado para una repetición.',
            style: TextStyle(fontSize: 14, color: k.muted),
          ),
        ],
      ],
    );
  }

  Future<void> _add(BuildContext context, Doc e) async {
    final own = store.myRoutines.where((r) => r['scope'] == 'personal').toList();
    await showSheet<void>(
      context,
      title: 'Agregar a una rutina',
      builder: (c) => Column(
        children: [
          for (final r in own)
            ListRow(
              onTap: () async {
                await store.saveRoutine({
                  ...r,
                  'items': [...r['items'], itemFor(e)],
                });
                if (c.mounted) Navigator.pop(c);
                if (context.mounted) toast(context, 'Agregado a ${r['name']}');
              },
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r['name']}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    plural((r['items'] as List).length, 'ejercicio', 'ejercicios'),
                    style: TextStyle(color: c.skin.muted),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          AppButton('Nueva rutina', Icons.add, () {
            Navigator.pop(c);
            push(context, RoutineEditor(start: e));
          }, look: own.isEmpty ? ButtonLook.main : ButtonLook.plain),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot(this.color, this.text);
  final Color color;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 11,
        height: 11,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
      const SizedBox(width: 7),
      Flexible(
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    ],
  );
}
