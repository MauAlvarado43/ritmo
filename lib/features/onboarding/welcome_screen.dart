import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../data/store/store.dart';
import 'about_step.dart';
import 'hello_step.dart';
import 'training_step.dart';

enum _Step { hello, about, training }

/// The first time: the gym's welcome, a few facts and how one wants to train.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  _Step _step = _Step.hello;

  void _go(_Step step) => setState(() => _step = step);

  Future<void> _end() => store.set('welcome', null);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: KeyedSubtree(
          key: ValueKey(_step),
          child: switch (_step) {
            _Step.hello => HelloStep(onDone: () => _go(_Step.about)),
            _Step.about => AboutStep(
              onDone: () async {
                // There is a coach to choose only in a gym, and for whoever has none.
                final canChoose = !Config.local && store.coach == null && store.gym != null;
                canChoose ? _go(_Step.training) : await _end();
              },
            ),
            _Step.training => TrainingStep(onDone: _end),
          },
        ),
      ),
    ),
  );
}
