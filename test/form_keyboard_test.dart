import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_local_first/app/theme.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/meal_dialog.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_form.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/name_dialog.dart';

void main() {
  final forms =
      <({String name, Widget Function() build, Key field, String save})>[
        (
          name: 'exercise',
          build: () => NameDialog(
            title: 'Agregar ejercicio',
            label: 'Ejercicio',
            hint: 'Press',
            submitLabel: 'Agregar',
            onSave: (_) async {},
          ),
          field: const Key('name-input'),
          save: 'Agregar',
        ),
        (
          name: 'meal',
          build: () => MealDialog(
            day: DateTime(2026, 10, 12),
            onSave: (_, _, _, _, _, _, _, _, _) async {},
          ),
          field: const Key('meal-name'),
          save: 'Guardar comida',
        ),
        (
          name: 'routine',
          build: () => RoutineForm(onSave: (_, _) async {}),
          field: const Key('routine-name'),
          save: 'Guardar rutina',
        ),
      ];
  for (final spec in forms) {
    testWidgets(
      '${spec.name}: typing retains usable form space and visible actions above the keyboard',
      (tester) async {
        tester.view.physicalSize = const Size(1170, 2532);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('es'),
            supportedLocales: const [Locale('es')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => spec.build(),
                  ),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();
        final field = find.byKey(spec.field),
            viewport = find.byType(Scrollable).first;
        final closedHeight = tester.getSize(viewport).height;
        await tester.tap(field);
        for (final keyboardHeight in [300.0, 360.0]) {
          tester.view.viewInsets = FakeViewPadding(bottom: keyboardHeight * 3);
          await tester.pumpAndSettle();
          await tester.enterText(field, 'Entrenamiento personal');
          await tester.pumpAndSettle();
          final area = tester.getRect(viewport),
              input = tester.getRect(field),
              save = tester.getRect(find.text(spec.save));
          expect(
            area.height,
            greaterThan(220),
            reason: 'The keyboard must leave space to read and edit the form.',
          );
          expect(field.hitTestable(), findsOneWidget);
          expect(input.top, greaterThanOrEqualTo(area.top - 1));
          expect(input.bottom, lessThanOrEqualTo(area.bottom + 1));
          expect(save.bottom, lessThan(844 - keyboardHeight));
          expect(area.bottom, lessThanOrEqualTo(save.top));
          expect(tester.takeException(), isNull);
        }
        tester.view.viewInsets = const FakeViewPadding();
        await tester.pumpAndSettle();
        expect(tester.getSize(viewport).height, closeTo(closedHeight, 1));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );
  }
}
