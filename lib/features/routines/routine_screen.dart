import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../ui/body/body_map.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/sheets.dart';
import '../exercises/exercise_screen.dart';
import '../session/session.dart';
import '../session/start_session.dart';
import 'routine_editor.dart';
import 'routine_text.dart';

class RoutineScreen extends LiveWidget {
  const RoutineScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final r = store.get('routines', id), k = context.skin;
    if (r == null) return const Scaffold();
    final items = (r['items'] as List).cast<Map>(),
        mine = r['member_id'] == store.myId,
        own = r['scope'] == 'personal',
        load = {
          for (final i in items)
            for (final m in i['muscles'] as List? ?? []) '$m': 3,
        };
    Future<void> copy() async {
      final id = newId();
      await store.saveRoutine({
        'id': id,
        'name': r['name'],
        'notes': r['notes'],
        'days': r['days'],
        'items': r['items'],
      });
      if (context.mounted) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => RoutineEditor(of: store.get('routines', id))),
        );
      }
    }

    return Screen(
      title: '${r['name']}',
      actions: [
        if (own)
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => push(context, RoutineEditor(of: r)),
          ),
        MoreMenu([
          MenuAction(
            Icons.content_copy,
            mine && !own ? 'Copiar para cambiarla' : 'Duplicar',
            copy,
            hint: 'La copia es tuya',
          ),
          if (own)
            MenuAction(Icons.delete_outline, 'Eliminar rutina', () async {
              if (await confirm(
                    context,
                    title: '¿Eliminar ${r['name']}?',
                    text: 'Tus entrenamientos con ella se quedan en el historial.',
                    action: 'Eliminar rutina',
                  ) &&
                  context.mounted) {
                Navigator.pop(context);
                await store.removeRoutine(id);
              }
            }, danger: true),
        ]),
      ],
      bottom: mine
          ? AppButton(
              Session.current == null ? 'Empezar' : 'Seguir con ${Session.current!.name}',
              Icons.play_arrow,
              items.isEmpty && Session.current == null ? null : () => startSession(context, r),
            )
          : AppButton('Copiar a mis rutinas', Icons.content_copy, copy),
      children: [
        Text(
          [
            plural(items.length, 'ejercicio', 'ejercicios'),
            daysText(r['days']),
            ?originOf(r),
          ].join(' · '),
          style: TextStyle(color: k.muted),
        ),
        if ('${r['notes'] ?? ''}'.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 12), child: Text('${r['notes']}')),
        const SizedBox(height: 10),
        for (final i in items)
          ListRow(
            onTap: () => push(
              context,
              ExerciseScreen(
                store.exercise('${i['exercise_id']}') ?? Doc.from({...i, 'id': i['exercise_id']}),
              ),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 84,
                  child: ExerciseMedia(
                    store.exercise('${i['exercise_id']}') ?? Doc.from(i),
                    radius: 5,
                    ratio: 4 / 3,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${i['name']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(goalText(Doc.from(i)), style: TextStyle(color: k.muted)),
                      if ('${i['note'] ?? ''}'.isNotEmpty)
                        Text('${i['note']}', style: TextStyle(fontSize: 14, color: k.muted)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: k.muted),
              ],
            ),
          ),
        if (load.isNotEmpty) ...[
          const SectionTitle('Lo que trabaja'),
          BodyPair(load, sex: store.user['sex'] ?? 'm'),
        ],
      ],
    );
  }
}
