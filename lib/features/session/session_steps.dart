import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import 'session.dart';

/// One line per exercise, filled as its sets are done. Tapping one goes to that exercise.
class SessionSteps extends StatelessWidget {
  const SessionSteps(this.session, {super.key});
  final Session session;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          for (final (i, exercise) in session.exercises.indexed)
            Expanded(
              child: Semantics(
                button: true,
                label: exercise.name,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => session.save({'index': i}),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        minHeight: i == session.index ? 6 : 4,
                        value: exercise.progress,
                        color: i == session.index ? skin.accent : skin.bar,
                        backgroundColor: skin.line,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
