import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/segmented_control.dart';
import '../workouts/log_workout_screen.dart';
import '../workouts/workout_screen.dart';
import 'history_view.dart';
import 'progress_view.dart';

class ProgressTab extends StatefulWidget {
  const ProgressTab({super.key});
  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> with LiveState {
  String? lift;
  DateTime month = DateTime(today.year, today.month);
  String view = 'progress';
  @override
  Widget build(BuildContext context) => Screen(
    title: 'Progreso',
    actions: [
      LinkButton(
        'Anotar',
        Icons.edit_calendar_outlined,
        () => push(context, const LogWorkoutScreen()),
      ),
    ],
    children: [
      SegmentedControl(
        value: view,
        options: const [('progress', 'Avance'), ('history', 'Historial')],
        onChanged: (v) => setState(() => view = v),
      ),
      const SizedBox(height: 18),
      if (store.workouts.isEmpty && store.list('runs').isEmpty)
        const EmptyState(
          Icons.show_chart,
          'Aquí verás tu avance',
          text: 'Guarda tu primer entrenamiento para empezar.',
        )
      else if (view == 'history')
        HistoryView(
          month: month,
          onMonth: (m) => setState(() => month = m),
          days: store.trainedDays,
          workouts: store.workouts,
          runs: store.list('runs'),
          open: (w) => push(context, WorkoutScreen(w['id'])),
        )
      else
        ProgressView(
          workouts: store.workouts,
          sets: store.list('sets'),
          goal: store.goals['weekly_workouts'],
          sex: store.user['sex'],
          lift: lift,
          onLift: (v) => setState(() => lift = v),
        ),
    ],
  );
}
