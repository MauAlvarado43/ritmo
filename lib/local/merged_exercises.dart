import 'dart:convert';

import 'package:flutter/services.dart';

import '../data/store/store.dart';
import '../domain/doc.dart';
import 'old_names.dart';

/// The catalog had some exercises twice and gave them long names. What was logged or planned with a repeated one goes
/// to the one that stays, and everything takes the name of today. The same with one's own that the catalog has.
Future<void> mergeExercises(Store store) async {
  final names = CatalogNames(store.catalog),
      merged = {
        ...jsonDecode(await rootBundle.loadString('assets/data/merged.json')) as Map,
        for (final e in store.list('exercises'))
          if (_onlyName(e)) e['id']: ?names.find(e['name'], e['muscles'] as List? ?? [])?['id'],
      };

  /// Null when there is nothing to change.
  Doc? current(Map of, String nameKey) {
    final id = merged[of['exercise_id']] ?? of['exercise_id'];
    final exercise = store.exercise(id);
    if (exercise == null || exercise['scope'] != 'general') return null;
    if (id == of['exercise_id'] && of[nameKey] == exercise['name']) return null;
    return {...Doc.from(of), 'exercise_id': id, nameKey: exercise['name']};
  }

  List<Map>? items(Object? of) {
    final all = [...(of as List? ?? []).cast<Map>()], changed = all.map((i) => current(i, 'name'));
    if (changed.every((i) => i == null)) return null;
    return [for (final i in all) current(i, 'name') ?? i];
  }

  for (final s in store.list('sets')) {
    final now = current(s, 'exercise_name');
    if (now != null) await store.put('sets', '${s['id']}', now, quiet: true);
  }
  for (final r in store.list('routines')) {
    final now = items(r['items']);
    if (now != null) await store.put('routines', '${r['id']}', {...r, 'items': now}, quiet: true);
  }
  final active = store.value<Map>('active'), now = items(active?['items']);
  if (now != null) await store.set('active', {...active!, 'items': now});
  for (final e in store.list('exercises')) {
    if (merged.containsKey(e['id']) && e['archived'] != true) {
      await store.put('exercises', '${e['id']}', {...e, 'archived': true}, quiet: true);
    }
  }
}

/// Without anything of one's own that would be lost: a video, how it is done or what it is done with.
bool _onlyName(Doc e) =>
    e['file'] == null &&
    e['media_id'] == null &&
    '${e['description'] ?? ''}'.isEmpty &&
    '${e['equipment'] ?? ''}'.isEmpty &&
    (e['steps'] as List? ?? []).isEmpty;
