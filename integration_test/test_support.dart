import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('No apareció $finder');
}

/// Native IME metrics can arrive after Flutter has stopped scheduling frames.
/// Wait for both stable geometry and an actual hit target before tapping.
Future<void> tapReady(WidgetTester tester, Finder finder) async {
  Rect? previous;
  var stable = 0;
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isEmpty) {
      continue;
    }
    final rect = tester.getRect(finder);
    stable = rect == previous && finder.hitTestable().evaluate().isNotEmpty
        ? stable + 1
        : 0;
    previous = rect;
    if (stable >= 3) {
      await tester.tap(finder);
      return;
    }
  }
  fail('No se estabilizó el botón $finder después del teclado Android.');
}
