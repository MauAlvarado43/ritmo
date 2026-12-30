// Goes through Ritmo on an emulator: bin/integration-test.sh
import 'dart:io';

import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/main.dart' as app;
import 'package:fitness_local_first/ui/media/exercise_media.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

late WidgetTester t;
Future<void> wait([int ms = 800]) async {
  for (var i = 0; i < ms ~/ 60; i++) {
    await t.pump(const Duration(milliseconds: 60));
  }
}

Future<void> shot(String name) async {
  await wait(1200);
  debugPrint('SHOT:$name');
  await wait(1400);
}

Finder see(String text) => find.textContaining(text, findRichText: true).hitTestable();
Future<void> until(Finder f, [int seconds = 12]) async {
  for (var i = 0; i < seconds * 10; i++) {
    if (f.evaluate().isNotEmpty) return;
    await t.pump(const Duration(milliseconds: 100));
  }
  fail('No aparece: $f');
}

Future<void> tap(Object what) async {
  final f = what is Finder ? what : see('$what');
  await until(f);
  await t.tap(f.first, warnIfMissed: false);
  await wait();
}

Future<void> down(String text) async {
  for (var i = 0; i < 25 && see(text).evaluate().isEmpty; i++) {
    await t.drag(
      find.byType(Scrollable).hitTestable().last,
      const Offset(0, -260),
      warnIfMissed: false,
    );
    await wait(240);
  }
  await until(see(text), 2);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('from the previous version to a session, a meal and a past workout', (x) async {
    t = x;
    // As if 0.8 had been here: an empty one is enough to go through the import on a real phone.
    final dir = await const MethodChannel('dev.localfirst.fitness/storage')
            .invokeMethod<String>('getNoBackupDirectory'),
        old = File('$dir/fitness.sqlite');
    final hadOld = await old.exists();
    await app.main();
    await wait(2500);
    if (!hadOld && store.value('welcome') == true) {
      await shot('hello');
      await tap('Empezar');
      await t.enterText(find.byType(TextField).first, 'Mau');
      FocusManager.instance.primaryFocus?.unfocus();
      await tap('Hombre');
      await shot('about');
      await tap('Continuar');
    }
    await until(see('Hola'));
    await shot('today');
    if (store.myRoutines.isEmpty) {
      await tap('Crear rutina');
      await t.enterText(find.byKey(const Key('routine-name')), 'Empuje');
      for (final d in ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom']) {
        await tap(d);
      }
      await tap('Agregar ejercicio');
      await until(find.byKey(const Key('search')));
      await t.enterText(find.byKey(const Key('search')), 'press de banca');
      await wait();
      await shot('catalog');
      await tap(find.byType(ExerciseMedia).hitTestable().first);
      await until(see('Guardar rutina'));
      await tap('Guardar rutina');
    }
    await until(see('Empezar'));
    await shot('ready');
    await tap(find.text('Empezar').hitTestable());
    await until(see('Guardar serie'));
    await tap(
      find.byTooltip('Más lb').evaluate().isEmpty
          ? find.bySemanticsLabel('Más lb')
          : find.byTooltip('Más lb'),
    );
    await shot('session');
    await tap('Guardar serie');
    await tap('Terminar');
    await tap(find.text('Terminar').hitTestable().last);
    await until(see('Lo que trabajaste'));
    await shot('summary');
    await down('Listo');
    await tap('Listo');
    expect(store.workouts, isNotEmpty);
    await tap(find.text('Progreso').hitTestable().last);
    await tap('Anotar');
    await until(see('Anotar entrenamiento'));
    await tap(find.text(store.myRoutines.first['name']).hitTestable().last);
    await shot('past');
    await tap('Guardar entrenamiento');
    expect(store.workouts.where((w) => w['source'] == 'manual'), isNotEmpty);
    await tap(find.text('Comida').hitTestable().last);
    await shot('food-empty');
    await down('Armar mi dieta');
    await tap('Armar mi dieta');
    await t.enterText(find.byKey(const Key('diet-name')), 'Volumen');
    await down('Agregar alimento');
    await tap('Agregar alimento');
    await t.enterText(find.byKey(const Key('food-search')), 'avena');
    await wait();
    await tap('Avena');
    await shot('diet');
    await tap('Guardar dieta');
    await until(see('Volumen'));
    await shot('food');
    await tap(find.text('Cuerpo').hitTestable().last);
    await shot('body-empty');
    await tap('Medirme');
    await t.enterText(find.byKey(const Key('m-height_cm')), '175');
    await t.enterText(find.byKey(const Key('m-weight_kg')), '80,4');
    await t.enterText(find.byKey(const Key('m-waist')), '86');
    await shot('measures');
    await tap('Guardar medidas');
    await wait();
    expect([store.user['height_cm'], store.latest('waist')], [175, 86]);
    await shot('body');
    await down('Agua');
    await tap('Agua');
    await tap('500 ml');
    expect(store.waterOn(DateTime.now()), 500);
    await shot('water');
    await tap(find.byTooltip('Volver').hitTestable());
    await tap('Sueño');
    await shot('sleep');
    await tap(find.byTooltip('Volver').hitTestable());
    await tap('Pasos');
    await shot('steps');
    await tap(find.byTooltip('Volver').hitTestable());
    await tap(find.text('Hoy').hitTestable().last);
    await tap(find.bySemanticsLabel('Tu perfil'));
    await shot('profile');
    await down('Respaldar');
    await shot('settings');
    await store.set('theme', 'dark');
    await store.set('color', '#D9531E');
    await wait();
    await tap(find.byTooltip('Volver').hitTestable());
    await shot('dark');
  });
}
