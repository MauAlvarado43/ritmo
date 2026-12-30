part of 'store.dart';

/// What a person changes apart from their logs. It shows at once and is sent when there is a connection.
mixin StoreActions on StoreQueries {
  Future<void> saveRoutine(Doc r) async {
    final isNew = get('routines', r['id']) == null, id = r['id'] ?? newId();
    final doc = {
      ...r,
      'id': id,
      'scope': 'personal',
      'member_id': myId,
      'owner_id': myId,
      'owner': user['name'],
      'updated_at': stamp(DateTime.now()),
    };
    await put('routines', id, doc);
    final body = {
      'name': doc['name'],
      'notes': doc['notes'] ?? '',
      'days': doc['days'],
      'items': [
        for (final i in doc['items'])
          (Doc.from(i)
            ..remove('name')
            ..remove('muscles')),
      ],
    };
    await _queue(
      isNew
          ? {
              'method': 'POST',
              'path': '/routines',
              'body': {...body, 'id': id, 'scope': 'personal'},
            }
          : {'method': 'PUT', 'path': '/routines/$id', 'body': body},
    );
  }

  Future<void> removeRoutine(String id) async {
    await remove('routines', id);
    await _queue({'method': 'DELETE', 'path': '/routines/$id'});
  }

  /// One's own diet; its totals become the day's targets.
  Future<void> saveDiet(Doc d) async {
    final isNew = get('diets', d['id']) == null, id = '${d['id'] ?? newId()}';
    await put('diets', id, {
      ...?get('diets', d['id']),
      ...d,
      'scope': 'personal',
      'member_id': myId,
      'owner_id': myId,
      'updated_at': stamp(DateTime.now()),
    });
    final body = {
      for (final k in ['name', 'notes', 'kcal', 'protein', 'carbs', 'fat', 'meals']) k: d[k],
    };
    await _queue(
      isNew
          ? {
              'method': 'POST',
              'path': '/diets',
              'body': {...body, 'id': id, 'scope': 'personal'},
            }
          : {'method': 'PUT', 'path': '/diets/$id', 'body': body},
    );
    // The server takes 800 kcal or more as a target; a smaller diet keeps the target there was.
    if ((d['kcal'] as num) >= 800) {
      await saveGoals({
        for (final k in ['kcal', 'protein', 'carbs', 'fat']) k: d[k],
      });
    }
  }

  Future<void> removeDiet(String id) async {
    await remove('diets', id);
    await _queue({'method': 'DELETE', 'path': '/diets/$id'});
  }

  /// Saves an exercise of one's own. The video stays on the phone until it is sent, and works from there meanwhile.
  Future<void> saveExercise(Doc e, {VideoCut? clip}) async {
    final old = get('exercises', e['id']), id = '${e['id'] ?? newId()}';
    final doc = {
      ...?old,
      ...e,
      'id': id,
      'scope': e['scope'] ?? 'personal',
      'owner_id': myId,
      'owner': user['name'],
    };
    if (clip != null) {
      final kept = File(
        p.join(
          (await Directory(p.join(files.path, 'clips')).create(recursive: true)).path,
          '${newId()}${p.extension(clip.path)}',
        ),
      );
      await File(clip.path).copy(kept.path);
      doc.addAll({
        'file': kept.path,
        'start': clip.start,
        'end': clip.end,
        'media_id': null,
        'video': null,
        'poster': null,
      });
    }
    if (old != null && old['name'] != doc['name']) await _rename(id, '${doc['name']}');
    await put('exercises', id, doc);
    await _queue({'exercise': id, 'isNew': old == null, 'clip': clip != null});
  }

  /// Routines, sessions and what is going on keep the name of each exercise: they take the new one.
  Future<void> _rename(String id, String name) async {
    List<Map> renamed(Object? items) => [
      for (final i in items as List? ?? [])
        i['exercise_id'] == id ? {...i as Map, 'name': name} : i as Map,
    ];
    bool has(Object? items) => (items as List? ?? []).any((i) => i['exercise_id'] == id);
    for (final r in list('routines').where((r) => has(r['items']))) {
      await put('routines', '${r['id']}', {...r, 'items': renamed(r['items'])}, quiet: true);
    }
    for (final s in list('sets').where((s) => s['exercise_id'] == id)) {
      await put('sets', '${s['id']}', {...s, 'exercise_name': name}, quiet: true);
    }
    final active = value<Map>('active');
    if (has(active?['items'])) {
      await set('active', {...active!, 'items': renamed(active['items'])});
    }
  }

  Future<void> removeExercise(String id) async {
    // A routine that already has it keeps it.
    final used = _of('routines')
            .any((r) => (r['items'] as List).any((i) => i['exercise_id'] == id)),
        e = get('exercises', id);
    used && e != null
        ? await put('exercises', id, {...e, 'archived': true})
        : await remove('exercises', id);
    await _queue({'method': 'DELETE', 'path': '/exercises/$id'});
  }

  Future<void> addFood(Doc f) async {
    final id = newId();
    await put('foods', id, {...f, 'mine': true});
    await _queue({
      'method': 'POST',
      'path': '/foods',
      'body': {...f, 'id': id},
    });
  }

  Future<void> saveGoals(Doc g) async {
    await set('me', {
      ...me,
      'goals': {...goals, ...g},
    });
    await _queue({'method': 'PUT', 'path': '/me/goals', 'body': g});
  }

  Future<void> saveProfile(Doc v) async {
    await set('me', {
      ...me,
      'user': {...user, ...v},
    });
    await _queue({'method': 'PATCH', 'path': '/me', 'body': v});
  }

  Future<void> saveSharing(Doc v) async {
    await set('me', {...me, 'sharing': v});
    await _queue({'method': 'PUT', 'path': '/me/sharing', 'body': v});
  }
}
