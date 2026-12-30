import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../data/store/store.dart';
import 'merged_exercises.dart';
import 'old_database.dart';
import 'reminders.dart';

const _storage = MethodChannel('dev.localfirst.fitness/storage');

/// The first time 1.0 opens it brings what the previous version had. Without anything to bring, it says hello.
Future<void> prepareLocal() async {
  await Reminder.listen();
  if (store.value('prepared') != true) await _firstTime();
  await mergeExercises(store);
}

Future<void> _firstTime() async {
  try {
    final folder = await _storage.invokeMethod<String>('getNoBackupDirectory');
    final old = File(p.join('$folder', 'fitness.sqlite'));
    await old.exists() ? await _bring(old) : await store.set('welcome', true);
    await store.set('prepared', true);
  } catch (e) {
    // The old file is still whole; it is tried again the next time, and from settings.
    await store.set('import_problem', '$e');
  }
}

Future<void> _bring(File old) async {
  await store.set('imported', await importOldDatabase(old, store));
  // It had always been dark.
  if (store.value('theme') == null) await store.set('theme', 'dark');
  await Reminder.schedule();
}
