part of 'store.dart';

/// Signing in and out.
mixin StoreAccount on StoreSync {
  Future<void> signIn(String path, Map body) async {
    await api.signIn(path, body);
    await set('me', Doc.from(await api.get('/me')));
    unawaited(sync());
  }

  Future<void> signOut() async {
    await sync().catchError((_) {});
    await api.signOut();
    await _wipe();
  }

  /// The next person to sign in on this phone finds nothing.
  @override
  Future<void> _wipe() async {
    final theme = _kv['theme'], cat = _kv['catalog'], tag = _kv['catalog_tag'];
    _docs.clear();
    _kv.clear();
    for (final t in ['docs', 'kv', 'outbox']) {
      await _db.delete(t);
    }
    for (final d in ['clips', 'photos']) {
      final f = Directory(p.join(files.path, d));
      if (await f.exists()) await f.delete(recursive: true);
    }
    if (theme != null) await set('theme', theme);
    if (cat != null) await set('catalog', cat);
    if (tag != null) await set('catalog_tag', tag);
    notifyListeners();
  }
}
