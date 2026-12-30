import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/strength.dart';
import 'session_exercise.dart';
import 'set_row.dart';
import 'set_sheet.dart';

/// The sets of the exercise: the ones done, the one now and the ones to come, next to last time's.
class SetsTable extends StatelessWidget {
  const SetsTable(this.exercise, this.values, {super.key});
  final SessionExercise exercise;

  /// What is being lifted now.
  final SetValues values;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SetRow([
        'Serie',
        'Anterior',
        exercise.timed ? 'Tiempo' : 'lb',
        exercise.timed ? '' : 'Reps',
      ], head: true),
      for (var i = 0; i < exercise.rows; i++) _row(context, i),
    ],
  );

  Widget _row(BuildContext context, int i) {
    final done = exercise.done, saved = i < done.length ? done[i] : null, now = i == done.length;
    final before = i < exercise.lastTime.length ? setText(exercise.lastTime[i]) : '';
    return SetRow(
      ['${i + 1}', before, ..._numbers(saved, now)],
      state: saved != null
          ? 2
          : now
          ? 1
          : 0,
      onTap: saved == null ? null : () => _correct(context, saved),
    );
  }

  Future<void> _correct(BuildContext context, Doc set) => showSetSheet(
    context,
    title: 'Corregir serie',
    values: SetValues.of(set),
    timed: exercise.timed,
    save: ('Guardar cambios', Icons.save_outlined),
    remove: ('Eliminar serie', Icons.delete_outline),
    onSave: (v) => store.put('sets', set['id'], {...set, ...v.changes(timed: exercise.timed)}),
    onRemove: () => store.remove('sets', set['id']),
  );

  List<String> _numbers(Doc? saved, bool now) {
    if (exercise.timed) {
      final seconds = saved?['seconds'] ?? (now ? values.seconds : null);
      return [seconds == null ? '' : '$seconds s', ''];
    }
    return saved == null
        ? [trim(values.lb), '${values.reps ?? ''}']
        : [trim(saved['weight_lb']), '${saved['reps']}'];
  }
}
