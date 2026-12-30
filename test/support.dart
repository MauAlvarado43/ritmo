import 'dart:io';

import 'package:fitness_local_first/data/api.dart';
import 'package:fitness_local_first/data/store/store.dart';
import 'package:fitness_local_first/data/vault.dart';
import 'package:fitness_local_first/domain/doc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class MemoryVault implements Vault {
  MemoryVault([this.value]);
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String? v) async => value = v;
}

const session = '{"access_token":"a","refresh_token":"r","expires_at":"2099-01-01T00:00:00Z"}';

void prepare() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;
  for (final c in ['magnesia/watch', 'magnesia/health', 'magnesia/screen']) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      MethodChannel(c),
      (_) async => null,
    );
  }
}

/// One that takes a while to save, as a phone does: what changed is drawn before it answers.
class SlowStore extends Store {
  SlowStore({super.api, super.path, super.folder});
  Future<void> _wait() => Future.delayed(const Duration(milliseconds: 20));

  @override
  Future<void> put(String kind, String id, Doc data, {bool send = true, bool quiet = false}) =>
      super.put(kind, id, data, send: send, quiet: quiet).then((_) => _wait());
  @override
  Future<void> set(String key, dynamic value) => super.set(key, value).then((_) => _wait());
  @override
  Future<void> remove(String kind, String id) => super.remove(kind, id).then((_) => _wait());
}

/// A store on a database of its own. `answer` plays the server; without it there is no connection.
Future<Store> openStore({
  Future<http.Response> Function(http.Request)? answer,
  String? path,
  bool signedIn = true,
  bool slow = false,
}) async {
  final dir = await Directory.systemTemp.createTemp('magnesia'),
      s = (slow ? SlowStore.new : Store.new)(
        api: Api(
          client: MockClient((r) => answer?.call(r) ?? (throw const SocketException('sin red'))),
          vault: MemoryVault(signedIn ? session : null),
        ),
        path: path ?? '${dir.path}/app.db',
        folder: dir,
      );
  await s.open();
  if (signedIn && s.me.isEmpty) {
    await s.set('me', {
      'user': {'id': 'yo', 'name': 'Dani Robles'},
      'roles': ['member'],
      'gym': {'name': 'Hierro Norte', 'color': '#0C6E6E'},
      'requests': [],
      'sharing': {'coach': [], 'gym': []},
    });
  }
  return s;
}
