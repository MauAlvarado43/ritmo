import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../ui/body/body_map.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/section_title.dart';
import 'workout_detail.dart';
import 'workout_header.dart';
import 'workout_sections.dart';

/// A finished session: the summary right after, and its detail from the history.
class WorkoutScreen extends LiveWidget {
  const WorkoutScreen(this.id, {super.key, this.fresh = false, this.doc, this.sets, this.sex});
  final String id;
  final bool fresh;

  /// Someone else's, when a coach looks at it.
  final Doc? doc;
  final List<Doc>? sets;
  final String? sex;

  @override
  Widget build(BuildContext context) {
    final workout = doc ?? store.get('workouts', id);
    if (workout == null) return const Scaffold();
    final detail = WorkoutDetail(workout, sets ?? store.setsOf(id), mine: doc == null);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          WorkoutHeader(detail, fresh: fresh),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final record in detail.records) ...[
                  RecordCard(record),
                  const SizedBox(height: 10),
                ],
                if (detail.notes.isNotEmpty) ...[
                  Text('«${detail.notes}»'),
                  const SizedBox(height: 10),
                ],
                const SectionTitle('Lo que trabajaste', top: 8),
                BodyPair(muscleLoad(detail.sets), sex: sex ?? store.user['sex'] ?? 'm', width: 270),
                const SectionTitle('Series'),
                for (final MapEntry(key: name, value: sets) in detail.byExercise.entries)
                  ExerciseSetsRow(name, sets),
                HeartRateSection(detail),
                if (fresh) ...[
                  const SizedBox(height: 24),
                  AppButton('Listo', Icons.check, () => Navigator.pop(context)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
