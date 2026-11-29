import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapTraining(WidgetTester tester, Finder f) async {
  Rect? prior;
  var stable = 0;
  for (var i = 0; i < 80; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    if (f.evaluate().isEmpty) {
      final scroll = find
          .byWidgetPredicate(
            (w) =>
                w is Scrollable &&
                (w.axisDirection == AxisDirection.down ||
                    w.axisDirection == AxisDirection.up),
          )
          .hitTestable();
      if (scroll.evaluate().isNotEmpty) {
        await tester.drag(scroll.last, const Offset(0, -140));
      }
      continue;
    }
    await tester.ensureVisible(f);
    await tester.pump(const Duration(milliseconds: 100));
    if (f.evaluate().isEmpty) continue;
    final rect = tester.getRect(f);
    stable = rect == prior && f.hitTestable().evaluate().isNotEmpty
        ? stable + 1
        : 0;
    prior = rect;
    if (stable >= 2) {
      await tester.tap(f);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('No se estabilizó el control $f');
}

Future<void> reviewSets(WidgetTester tester) async {
  await tapTraining(tester, find.byKey(const Key('workout-options')));
  await tapTraining(tester, find.text('Ver y corregir series'));
}

Future<void> openLoad(WidgetTester tester) async {
  await tapTraining(tester, find.byKey(const Key('adjust-load')));
}

Future<void> applyLoad(WidgetTester tester, String value) async {
  await openLoad(tester);
  await tester.enterText(find.byKey(const Key('quick-load')), value);
  await tester.tap(find.text('Aplicar carga'));
  await tester.pumpAndSettle();
}
