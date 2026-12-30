import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/brand_header.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/sheets.dart';
import 'log_workout_screen.dart';
import 'workout_detail.dart';

/// The name of the session, when it was and its figures, over the gym's color.
class WorkoutHeader extends StatelessWidget {
  const WorkoutHeader(this.detail, {super.key, required this.fresh});
  final WorkoutDetail detail;

  /// It was just finished.
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final color = context.skin.onBrand;
    return BrandHeader(
      children: [
        Row(
          children: [
            Transform.translate(
              offset: const Offset(-12, 0),
              child: IconButton(
                tooltip: 'Volver',
                icon: Icon(fresh ? Icons.close : Icons.arrow_back, color: color),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const Spacer(),
            if (detail.mine) MoreMenu(_actions(context), color: color),
          ],
        ),
        Text('${detail.workout['name']}', style: numStyle(40, color: color)),
        const SizedBox(height: 4),
        Text(_when, style: TextStyle(fontSize: 17, color: color)),
        const SizedBox(height: 18),
        BrandStats(_stats),
      ],
    );
  }

  String get _when => !fresh
      ? '${fullDate(detail.start)}, ${clock(detail.start)}'
      : detail.seconds < 60
      ? 'Terminado'
      : 'Terminado en ${duration(detail.seconds)}';

  List<(String, String)> get _stats {
    final sets = detail.sets.length, exercises = detail.byExercise.length;
    return [
      ('$sets', sets == 1 ? 'serie' : 'series'),
      (number(volume(detail.sets)), 'lb en total'),
      if (fresh || !detail.mine && detail.workout['avg_hr'] != null)
        ('$exercises', exercises == 1 ? 'ejercicio' : 'ejercicios')
      else
        (duration(detail.seconds), 'de tiempo'),
    ];
  }

  List<MenuAction> _actions(BuildContext context) => [
    MenuAction(
      Icons.edit_outlined,
      'Corregir',
      () => push(context, LogWorkoutScreen(of: detail.workout)),
      hint: 'Fecha, ejercicios y series',
    ),
    MenuAction(Icons.edit_note, 'Cambiar nota', () => _editNote(context, detail.workout)),
    MenuAction(
      Icons.delete_outline,
      'Eliminar entrenamiento',
      () => _delete(context),
      danger: true,
    ),
  ];

  Future<void> _delete(BuildContext context) async {
    final sure = await confirm(
      context,
      title: '¿Eliminar este entrenamiento?',
      text: 'Se borran sus ${detail.sets.length} series y deja de contar en tu progreso.',
      action: 'Eliminar entrenamiento',
    );
    if (!sure || !context.mounted) return;
    Navigator.pop(context);
    await store.remove('workouts', detail.id);
  }
}

Future<void> _editNote(BuildContext context, Doc workout) {
  final note = TextEditingController(text: workout['notes']);
  return showSheet<void>(
    context,
    title: 'Nota',
    builder: (sheet) => Column(
      children: [
        TextField(controller: note, autofocus: true, maxLines: 3, maxLength: 500),
        const SizedBox(height: 8),
        AppButton('Guardar nota', Icons.save_outlined, () async {
          await store.put('workouts', workout['id'], {...workout, 'notes': note.text.trim()});
          if (sheet.mounted) Navigator.pop(sheet);
        }),
      ],
    ),
  );
}
