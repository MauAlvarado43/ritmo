import 'package:flutter/material.dart';

import 'test_support.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitness_local_first/app/theme.dart';
import 'package:fitness_local_first/features/nutrition/presentation/widgets/meal_dialog.dart';
import 'package:fitness_local_first/features/routines/presentation/widgets/routine_form.dart';
import 'package:fitness_local_first/features/workouts/presentation/widgets/name_dialog.dart';
import 'package:fitness_local_first/ui/form_page.dart';
import 'package:fitness_local_first/features/reminders/presentation/widgets/reminder_time_form.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final forms =
      <({String name, Widget Function() build, Key field, String save})>[
        (
          name: 'reminder time',
          build: () => const ReminderTimeForm(minuteOfDay: 960),
          field: const Key('reminder-hour'),
          save: 'Guardar hora',
        ),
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
          field: const Key('meal-description'),
          save: 'Guardar comida',
        ),
        (
          name: 'routine editor',
          build: () => RoutineForm(onSave: (_, _) async {}),
          field: const Key('routine-name'),
          save: 'Guardar rutina',
        ),
        (
          name: 'routine',
          build: () => const RoutineExerciseForm(),
          field: const Key('routine-exercise-name'),
          save: 'Guardar ejercicio',
        ),
      ];
  for (final spec in forms) {
    testWidgets(
      'Android keyboard: ${spec.name} field and actions remain visible while typing',
      (tester) async {
        try {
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
          await tapReady(tester, find.text('Abrir'));
          await tester.pumpAndSettle();
          final field = find.byKey(spec.field), page = find.byType(FormPage);
          await tester.ensureVisible(field);
          await tapReady(tester, field);
          for (
            var i = 0;
            i < 50 && MediaQuery.viewInsetsOf(tester.element(page)).bottom == 0;
            i++
          ) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          await tester.pumpAndSettle();
          final inset = MediaQuery.viewInsetsOf(tester.element(page)).bottom;
          expect(
            inset,
            greaterThan(0),
            reason: 'The test must actually open Android’s software keyboard.',
          );
          await tester.enterText(
            field,
            spec.name == 'reminder time'
                ? '18'
                : 'Texto de prueba con teclado abierto',
          );
          await tester.pumpAndSettle();
          final viewport = tester.getRect(find.byType(Scrollable).first),
              input = tester.getRect(field),
              save = tester.getRect(find.text(spec.save));
          final keyboardTop =
              tester.view.physicalSize.height / tester.view.devicePixelRatio -
              inset;
          expect(viewport.height, greaterThan(200));
          expect(field.hitTestable(), findsOneWidget);
          expect(input.top, greaterThanOrEqualTo(viewport.top - 1));
          expect(input.bottom, lessThanOrEqualTo(viewport.bottom + 1));
          expect(save.bottom, lessThan(keyboardTop));
          expect(viewport.bottom, lessThanOrEqualTo(save.top));
          if (spec.name == 'routine editor') {
            final label = tester.getRect(find.text('Nombre de la rutina'));
            expect(label.top, greaterThanOrEqualTo(viewport.top));
            expect(
              label.top,
              greaterThan(tester.getRect(find.byType(AppBar).last).bottom),
            );
          }
          expect(tester.takeException(), isNull);
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byType(Scrollable).first).height,
            greaterThan(viewport.height),
          );
        } finally {
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      },
    );
  }
}
