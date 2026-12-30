import 'dart:async';

import 'package:fitness_local_first/data/live.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/features/session/session.dart';
import 'package:fitness_local_first/features/session/session_screen.dart';
import 'package:fitness_local_first/features/session/start_session.dart';
import 'package:fitness_local_first/ui/theme/skin.dart';
import 'package:fitness_local_first/ui/widgets/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// What a button does may take the button itself off the screen. It has to finish all the same.
void main() {
  prepare();
  setUp(() async => store = await openStore(signedIn: false, slow: true));

  Widget app(Widget child) => MaterialApp(
    theme: Skin.of(const Color(0xFF0C6E6E), dark: false).theme,
    home: Scaffold(body: child),
  );

  /// Draws what changed before letting the store answer.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 80; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
    }
  }

  testWidgets('a session opens and closes although the card that asked for it goes away', (
    tester,
  ) async {
    await tester.pumpWidget(app(const _OnlyWithoutSession()));
    await tester.tap(find.text('Empezar'));
    await settle(tester);
    expect(find.byType(SessionScreen), findsOneWidget);
    await tester.tap(find.text('Terminar'));
    await settle(tester);
    await tester.tap(find.text('Descartar sesión'));
    await settle(tester);
    expect(find.byType(SessionScreen), findsNothing);
    expect(find.text('Empezar'), findsOneWidget);
  });

  testWidgets('says how it went although whoever asked goes away', (tester) async {
    await tester.pumpWidget(app(const _GoesAway()));
    await tester.tap(find.text('Aceptar'));
    await settle(tester);
    expect(find.text('Aceptar'), findsNothing);
    _answer.complete();
    await settle(tester);
    expect(find.text('Listo'), findsOneWidget);
  });
}

class _OnlyWithoutSession extends LiveWidget {
  const _OnlyWithoutSession();
  @override
  Widget build(BuildContext context) =>
      Session.current == null ? const _Start() : const Text('En curso');
}

class _Start extends StatelessWidget {
  const _Start();
  @override
  Widget build(BuildContext context) =>
      TextButton(onPressed: () => startSession(context, null), child: const Text('Empezar'));
}

/// What the server takes to answer.
final _answer = Completer<void>();

class _GoesAway extends LiveWidget {
  const _GoesAway();
  @override
  Widget build(BuildContext context) =>
      store.value('done') == true ? const SizedBox() : const _Accept();
}

class _Accept extends StatelessWidget {
  const _Accept();
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => attempt(context, () async {
      await store.set('done', true);
      await _answer.future;
    }, done: 'Listo'),
    child: const Text('Aceptar'),
  );
}
