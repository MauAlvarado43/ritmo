import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/features/body/measure_form.dart';
import 'package:fitness_local_first/ui/theme/skin.dart';
import 'package:fitness_local_first/ui/widgets/above_system_bar.dart';
import 'package:fitness_local_first/ui/widgets/screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

final _theme = Skin.of(const Color(0xFF0C6E6E), dark: false).theme;

void main() {
  prepare();
  setUp(() async => store = await openStore(signedIn: false));

  testWidgets('nothing stays under the buttons of the phone', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 800)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: 48)
      ..viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    Future<void> show(Widget? bottom) => tester.pumpWidget(
      MaterialApp(
        theme: _theme,
        builder: (_, child) => AboveSystemBar(child: child!),
        home: Screen(
          title: 'Lista',
          bottom: bottom,
          children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('Fila $i'))],
        ),
      ),
    );
    await show(null);
    for (var i = 0; i < 3; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
    }
    expect(tester.getRect(find.byType(ListView)).bottom, 752);
    expect(tester.getRect(find.text('Fila 39')).bottom, lessThan(752));
    // And a button at the bottom is not pushed up twice.
    await show(const SizedBox(height: 50, child: Text('Guardar')));
    expect(tester.getRect(find.text('Guardar')).top, 752 - 12 - 50);
  });

  testWidgets('height goes to the profile, and weight and waist to the day', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: _theme, home: const MeasureForm()));
    Future<void> write(String key, String text) => tester.enterText(find.byKey(Key(key)), text);
    expect(find.byKey(const Key('m-neck')), findsNothing);
    await write('m-height_cm', '20');
    await tester.tap(find.text('Guardar medidas'));
    await tester.pump();
    expect(find.textContaining('Revisa estatura'), findsOneWidget);
    await write('m-height_cm', '175');
    await write('m-weight_kg', '80,4');
    await write('m-waist', '86');
    await tester.runAsync(() async {
      await tester.tap(find.text('Guardar medidas'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    expect(store.user['height_cm'], 175);
    final saved = store.list('measurements').single;
    expect([saved['weight_kg'], saved['waist'], saved['height_cm']], [80.4, 86, null]);
    await tester.pumpWidget(const SizedBox());
  });
}
