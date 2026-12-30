import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/feedback.dart';
import 'current_exercise.dart';
import 'session.dart';
import 'session_exercise.dart';
import 'session_steps.dart';
import 'session_top_bar.dart';
import 'set_recorder.dart';

const _screen = MethodChannel('magnesia/screen');

/// Training: one exercise at a time, with the next set always ready to save.
class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> with LiveState {
  late final Timer _clock;

  /// What was changed by hand and is not saved yet, by exercise and its place in the routine.
  final Map<String, SetValues> _typed = {};
  bool _rang = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      _endRest();
      if (mounted) setState(() {});
    });
    // The phone lies on the bench: the screen stays on while one trains.
    _keepOn(true);
  }

  @override
  void dispose() {
    _clock.cancel();
    _keepOn(false);
    super.dispose();
  }

  void _keepOn(bool on) => _screen.invokeMethod('keep', on).catchError((_) => null);

  void _endRest() {
    final session = Session.current, until = session?.restUntil;
    if (until == null || _rang || DateTime.now().isBefore(until)) return;
    _rang = true;
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    session!.skipRest();
  }

  static String _keyOf(Session session, SessionExercise exercise) =>
      '${session.index}/${exercise.id}';

  Future<void> _save(Session session, SessionExercise exercise, SetValues values) async {
    unawaited(HapticFeedback.mediumImpact());
    _typed.remove(_keyOf(session, exercise));
    _rang = false;
    final saved = await session.record(values);
    if (saved.record && mounted) {
      toast(context, 'Marca nueva: ${trim(values.lb)} lb × ${values.reps}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = Session.current;
    if (session == null) return const Scaffold();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SessionTopBar(session),
            SessionSteps(session),
            if (session.items.isEmpty)
              const Expanded(child: Center(child: _NothingYet()))
            else
              ..._training(session),
          ],
        ),
      ),
    );
  }

  List<Widget> _training(Session session) {
    final exercise = session.exercises[session.index];
    final key = _keyOf(session, exercise), values = _typed[key] ?? exercise.proposal;
    return [
      Expanded(child: CurrentExercise(session, exercise, values)),
      SetRecorder(
        session: session,
        exercise: exercise,
        values: values,
        onChanged: (v) => setState(() => _typed[key] = v),
        onSave: () => _save(session, exercise, values),
      ),
    ];
  }
}

class _NothingYet extends StatelessWidget {
  const _NothingYet();
  @override
  Widget build(BuildContext context) => EmptyState(
    Icons.fitness_center,
    'Elige tu primer ejercicio',
    action: SizedBox(
      width: 240,
      child: AppButton('Agregar ejercicio', Icons.add, () => addExerciseTo(context)),
    ),
  );
}
