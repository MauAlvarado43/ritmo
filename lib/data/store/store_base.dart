part of 'store.dart';

/// The database, and the copy of it in memory that the screens read.
abstract class StoreBase extends ChangeNotifier {
  StoreBase({Api? api, this.path, this.folder}) : api = api ?? Api();
  final Api api;

  /// Only for tests: where the database and the files go.
  final String? path;
  final Directory? folder;
  late Database _db;
  late Directory files;
  final Map<String, Map<String, Doc>> _docs = {};
  final Map<String, dynamic> _kv = {};
  List<Doc> catalog = [];
  final Map<String, Doc> _general = {};
  bool ready = false, syncing = false;
  String? syncProblem;
  Timer? _later;

  static Future<void> _create(Database db, int _) async {
    await db.execute(
      'create table docs (kind text not null, id text not null, data text not null, changed_at text not null, dirty integer not null default 0, deleted integer not null default 0, primary key (kind, id))',
    );
    await db.execute('create index docs_dirty on docs (dirty)');
    await db.execute('create table kv (key text primary key, value text not null)');
    await db.execute(
      'create table outbox (n integer primary key autoincrement, job text not null)',
    );
  }

  Future<void> open() async {
    files = folder ?? await getApplicationDocumentsDirectory();
    _db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'app.db'),
      version: 1,
      onCreate: _create,
      onConfigure: (db) => db.rawQuery('pragma journal_mode = wal'),
    );
    for (final r in await _db.query('docs', where: 'deleted = 0')) {
      (_docs['${r['kind']}'] ??= {})['${r['id']}'] = jsonDecode('${r['data']}');
    }
    for (final r in await _db.query('kv')) {
      _kv['${r['key']}'] = jsonDecode('${r['value']}');
    }
    _setCatalog(
      _kv['catalog'] ?? jsonDecode(await rootBundle.loadString('assets/data/catalog.json')),
    );
    if (Config.local && list('foods').isEmpty && _kv['foods_loaded'] == null) {
      for (final f in jsonDecode(await rootBundle.loadString('assets/data/foods.json'))) {
        await put('foods', newId(), Doc.from(f));
      }
      await set('foods_loaded', true);
    }
    if (!Config.local) {
      await api.load();
      api.onSignedOut = () => _wipe();
    }
    ready = true;
    notifyListeners();
  }

  void _setCatalog(List rows) {
    catalog = rows.map((e) => {'scope': 'general', ...Doc.from(e)}).toList()
      ..sort((a, b) => plain(a['name']).compareTo(plain(b['name'])));
    _general
      ..clear()
      ..addEntries(catalog.map((e) => MapEntry('${e['id']}', e)));
  }

  Iterable<Doc> _of(String kind) => (_docs[kind] ?? const {}).values;
  List<Doc> list(String kind) => _of(kind).toList();
  Doc? get(String kind, String? id) => _docs[kind]?[id];
  T? value<T>(String key) => _kv[key] as T?;

  List<Doc> setsOf(String workout) =>
      _of('sets').where((s) => s['workout_id'] == workout).toList()
        ..sort((a, b) => (a['position'] as int).compareTo(b['position']));
  Iterable<Doc> setsSince(DateTime d) => _of('sets').where((s) => !at(s['done_at']).isBefore(d));

  Future<void> put(String kind, String id, Doc data, {bool send = true, bool quiet = false}) async {
    data = {...data, 'id': id};
    (_docs[kind] ??= {})[id] = data;
    final log = logKinds.contains(kind);
    await _db.insert('docs', {
      'kind': kind,
      'id': id,
      'data': jsonEncode(data),
      'changed_at': stamp(DateTime.now()),
      'dirty': log && send && !Config.local ? 1 : 0,
      'deleted': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    if (!quiet) notifyListeners();
    if (log && send) _soon();
  }

  /// After several quiet changes.
  void touch() {
    notifyListeners();
    _soon();
  }

  Future<void> remove(String kind, String id) async {
    _docs[kind]?.remove(id);
    if (kind == 'workouts') {
      // The server drops the sets of a deleted session on its own.
      for (final s in setsOf(id)) {
        _docs['sets']!.remove(s['id']);
        await _db.delete('docs', where: "kind = 'sets' and id = ?", whereArgs: [s['id']]);
      }
    }
    if (logKinds.contains(kind) && !Config.local) {
      await _db.update(
        'docs',
        {'deleted': 1, 'dirty': 1, 'changed_at': stamp(DateTime.now())},
        where: 'kind = ? and id = ?',
        whereArgs: [kind, id],
      );
    } else {
      await _db.delete('docs', where: 'kind = ? and id = ?', whereArgs: [kind, id]);
    }
    notifyListeners();
    _soon();
  }

  Future<void> set(String key, dynamic value) async {
    if (value == null) {
      _kv.remove(key);
      await _db.delete('kv', where: 'key = ?', whereArgs: [key]);
    } else {
      _kv[key] = value;
      await _db.insert('kv', {
        'key': key,
        'value': jsonEncode(value),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    notifyListeners();
  }

  Future<void> close() => _db.close();

  /// Sends what changed in a moment, if there is a server.
  void _soon();

  /// Something to ask the server as soon as possible, in order.
  Future<void> _queue(Doc job);

  Future<void> _wipe();
}
