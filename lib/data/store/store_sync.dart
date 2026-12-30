part of 'store.dart';

/// Sending what changed here and bringing what changed elsewhere.
///
/// Logs are marked in `docs` and travel together; the rest waits in order in `outbox`.
mixin StoreSync on StoreQueries {
  /// Something to ask the server as soon as possible, in order. On a local build there is nobody to ask.
  @override
  Future<void> _queue(Doc job) async {
    if (Config.local) return;
    await _db.insert('outbox', {'job': jsonEncode(job)});
    _soon();
  }

  Future<int> get waiting async => Config.local
      ? 0
      : Sqflite.firstIntValue(
              await _db.rawQuery(
                'select (select count(*) from docs where dirty = 1) + (select count(*) from outbox)',
              ),
            ) ??
            0;

  @override
  void _soon() {
    if (Config.local || !api.signedIn) return;
    _later?.cancel();
    _later = Timer(const Duration(seconds: 2), () => sync().catchError((_) {}));
  }

  Future<void>? _run;

  /// Sends what is waiting and brings what changed. Safe to call at any time.
  Future<void> sync() => Config.local || !api.signedIn
      ? Future.value()
      : _run ??= _sync().whenComplete(() => _run = null);

  Future<void> _sync() async {
    syncing = true;
    notifyListeners();
    try {
      await _sendOutbox();
      await _sendLogs();
      await _bringCatalog();
      syncProblem = null;
    } on ApiError catch (e) {
      syncProblem = e.offline ? null : e.message;
      rethrow;
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  Future<void> _sendOutbox() async {
    for (final row in await _db.query('outbox', orderBy: 'n')) {
      final Doc job = jsonDecode('${row['job']}');
      try {
        if (job['exercise'] != null) {
          await _sendExercise(job);
        } else {
          await api.call(job['method'], job['path'], body: job['body']);
        }
      } on ApiError catch (e) {
        // Without a connection it waits. If the server refuses it, asking again would not change the answer.
        if (e.offline || e.status == 401 || e.status == 429) rethrow;
        syncProblem = e.message;
      }
      await _db.delete('outbox', where: 'n = ?', whereArgs: [row['n']]);
    }
  }

  Future<void> _sendExercise(Doc job) async {
    final id = job['exercise'], e = get('exercises', id);
    if (e == null) return;
    String? media = e['media_id'];
    final file = e['file'] == null ? null : File(e['file']);
    if (job['clip'] == true && file != null && await file.exists()) {
      media = (await api.upload(
        '/media',
        file,
        fields: {'start': '${e['start']}', 'end': '${e['end']}'},
      ))['id'];
      await put('exercises', id, {...e, 'media_id': media}, quiet: true);
    }
    final body = {
      for (final k in [
        'name',
        'description',
        'steps',
        'muscles',
        'secondary',
        'equipment',
        'level',
        'tracking',
        'shared_with_coach',
      ])
        if (e[k] != null) k: e[k],
      'media_id': media,
    };
    job['isNew'] == true
        ? await api.call('POST', '/exercises', body: {...body, 'id': id, 'scope': e['scope']})
        : await api.call('PUT', '/exercises/$id', body: body);
  }

  Future<void> _sendLogs() async {
    while (true) {
      // Sessions first: a set needs its own to exist.
      final rows = await _db.query(
        'docs',
        where: 'dirty = 1',
        orderBy: "case kind when 'workouts' then 0 else 1 end, changed_at",
        limit: 400,
      );
      final reply = Doc.from(
        await api.call(
          'POST',
          '/me/sync',
          body: {
            'since': _kv['since'],
            'changes': [
              for (final r in rows)
                {
                  'kind': r['kind'],
                  'id': r['id'],
                  'changed_at': r['changed_at'],
                  'deleted': r['deleted'] == 1,
                  'data': jsonDecode('${r['data']}'),
                },
            ],
          },
        ),
      );
      final batch = _db.batch();
      for (final r in rows) {
        // Only if it did not change again while it was on its way.
        final same = [r['kind'], r['id'], r['changed_at']];
        batch.delete(
          'docs',
          where: 'kind = ? and id = ? and changed_at = ? and deleted = 1',
          whereArgs: same,
        );
        batch.update(
          'docs',
          {'dirty': 0},
          where: 'kind = ? and id = ? and changed_at = ?',
          whereArgs: same,
        );
      }
      await batch.commit(noResult: true);
      await _take(reply);
      if (rows.length < 400) return;
    }
  }

  Future<void> _take(Doc reply) async {
    final dirty = {
      for (final r in await _db.query('docs', columns: ['kind', 'id'], where: 'dirty = 1'))
        '${r['kind']}/${r['id']}',
    };
    final busy = {
      for (final r in await _db.query('outbox'))
        ...RegExp(r'[0-9a-f-]{36}').allMatches('${r['job']}').map((m) => m[0]),
    };
    final batch = _db.batch();
    void write(String kind, Doc d) {
      (_docs[kind] ??= {})['${d['id']}'] = d;
      batch.insert('docs', {
        'kind': kind,
        'id': d['id'],
        'data': jsonEncode(d),
        'changed_at': stamp(DateTime.now()),
        'dirty': 0,
        'deleted': 0,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    (reply['logs'] as Map).forEach((kind, rows) {
      for (final raw in rows) {
        final d = Doc.from(raw);
        if (dirty.contains('$kind/${d['id']}')) continue;
        if (d.remove('deleted') == true) {
          _docs[kind]?.remove(d['id']);
          batch.delete('docs', where: 'kind = ? and id = ?', whereArgs: [kind, d['id']]);
        } else {
          write('$kind', d);
        }
      }
    });
    // Plans come whole each time: what is not there is no longer theirs.
    for (final kind in ['routines', 'diets', 'exercises', 'foods']) {
      final now = {for (final d in reply[kind]) '${d['id']}': Doc.from(d)};
      for (final id in (_docs[kind] ?? {}).keys.toList()) {
        if (now.containsKey(id) || busy.contains(id)) continue;
        _docs[kind]!.remove(id);
        batch.delete('docs', where: 'kind = ? and id = ?', whereArgs: [kind, id]);
      }
      now.forEach((id, d) {
        if (busy.contains(id)) return;
        final old = _docs[kind]?[id];
        // The recording in the phone is used until the server finishes with its copy.
        if (old?['file'] != null && d['video'] == null) {
          d.addAll({'file': old!['file'], 'start': old['start'], 'end': old['end']});
        }
        write(kind, d);
      });
    }
    await batch.commit(noResult: true);
    final fresh = Doc.from(reply['me']);
    if (busy.isEmpty && (await _db.query('outbox', limit: 1)).isEmpty) await set('me', fresh);
    await set('since', reply['server_time']);
  }

  Future<void> _bringCatalog() async {
    final last = _kv['catalog_at'];
    if (last != null &&
        DateTime.parse(last).isAfter(DateTime.now().subtract(const Duration(hours: 12)))) {
      return;
    }
    final fresh = await api.getIfChanged('/exercises/catalog', _kv['catalog_tag']);
    if (fresh != null) {
      await set('catalog', fresh.$1);
      await set('catalog_tag', fresh.$2);
      _setCatalog(fresh.$1);
    }
    await set('catalog_at', DateTime.now().toIso8601String());
  }

  /// Asks the server and remembers the answer, to show something without a connection (what a coach sees).
  Future<dynamic> remote(String path) async {
    try {
      final v = await api.get(path);
      await set('remote:$path', v);
      return v;
    } on ApiError catch (e) {
      final kept = _kv['remote:$path'];
      if (e.offline && kept != null) return kept;
      rethrow;
    }
  }

  dynamic kept(String path) => _kv['remote:$path'];
}
