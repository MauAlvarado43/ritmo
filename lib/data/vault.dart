import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the session lives. Tests use one in memory.
abstract class Vault {
  Future<String?> read();
  Future<void> write(String? value);
}

class SecureVault implements Vault {
  static const _store = FlutterSecureStorage();
  @override
  Future<String?> read() => _store.read(key: 'session').catchError((_) => null);
  @override
  Future<void> write(String? v) =>
      v == null ? _store.delete(key: 'session') : _store.write(key: 'session', value: v);
}
