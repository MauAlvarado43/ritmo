import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config.dart';
import 'api_error.dart';
import 'vault.dart';

class Api {
  Api({http.Client? client, Vault? vault})
    : _http = client ?? http.Client(),
      _vault = vault ?? SecureVault();
  final http.Client _http;
  final Vault _vault;
  String? _access, _refresh;
  DateTime _expires = DateTime(2000);
  Future<void>? _renewing;

  /// Called when the server says the session is over.
  void Function()? onSignedOut;
  bool get signedIn => _refresh != null;

  Future<void> load() async {
    final saved = await _vault.read();
    if (saved != null) _keep(jsonDecode(saved));
  }

  void _keep(Map t) {
    _access = t['access_token'];
    _refresh = t['refresh_token'];
    _expires = DateTime.parse(t['expires_at']);
  }

  Future<void> _save(Map t) async {
    _keep(t);
    await _vault.write(jsonEncode(t));
  }

  Future<void> forget() async {
    _access = _refresh = null;
    await _vault.write(null);
  }

  Future<void> signIn(String path, Map body) async =>
      _save(await _send('POST', path, body: {...body, 'device': 'App'}, auth: false));
  Future<void> signOut() async {
    if (signedIn) await call('POST', '/auth/logout').catchError((_) => null);
    await forget();
  }

  Future<void> _renew() => _renewing ??= () async {
    try {
      await _save(
        await _send('POST', '/auth/refresh', body: {'refresh_token': _refresh}, auth: false),
      );
    } on ApiError catch (e) {
      if (e.status == 401) {
        await forget();
        onSignedOut?.call();
      }
      rethrow;
    } finally {
      _renewing = null;
    }
  }();

  Future<dynamic> call(String method, String path, {Object? body}) async {
    if (_expires.isBefore(DateTime.now().add(const Duration(seconds: 60)))) await _renew();
    try {
      return await _send(method, path, body: body);
    } on ApiError catch (e) {
      if (e.status != 401) rethrow;
      await _renew();
      return _send(method, path, body: body);
    }
  }

  Future<dynamic> get(String path) => call('GET', path);

  /// Without a session: what an invitation says.
  Future<dynamic> peek(String path) => _send('GET', path, auth: false);

  Future<dynamic> _send(String method, String path, {Object? body, bool auth = true}) =>
      _guard(() async {
        final r = http.Request(method, Uri.parse(Config.api + path));
        if (auth && _access != null) r.headers['authorization'] = 'Bearer $_access';
        if (body != null) {
          r.headers['content-type'] = 'application/json';
          r.body = jsonEncode(body);
        }
        return _read(
          await http.Response.fromStream(await _http.send(r).timeout(const Duration(seconds: 25))),
        );
      });

  Future<dynamic> upload(String path, File file, {Map<String, String> fields = const {}}) async {
    if (_expires.isBefore(DateTime.now().add(const Duration(minutes: 2)))) await _renew();
    return _guard(() async {
      final r = http.MultipartRequest('POST', Uri.parse(Config.api + path))
        ..headers['authorization'] = 'Bearer $_access'
        ..fields.addAll(fields)
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
      return _read(
        await http.Response.fromStream(await _http.send(r).timeout(const Duration(minutes: 5))),
      );
    });
  }

  /// The answer and its tag, or null when what the phone has is still current.
  Future<(dynamic, String?)?> getIfChanged(String path, String? tag) async {
    if (_expires.isBefore(DateTime.now().add(const Duration(seconds: 60)))) await _renew();
    return _guard(() async {
      final r = await _http
          .get(
            Uri.parse(Config.api + path),
            headers: {'authorization': 'Bearer $_access', 'if-none-match': ?tag},
          )
          .timeout(const Duration(seconds: 40));
      return r.statusCode == 304 ? null : (_read(r), r.headers['etag']);
    });
  }

  Future<T> _guard<T>(Future<T> Function() work) async {
    try {
      return await work();
    } on ApiError {
      rethrow;
    } on Exception catch (_) {
      throw ApiError('No hay conexión. Inténtalo cuando tengas internet.', 0);
    }
  }

  dynamic _read(http.Response r) {
    dynamic data;
    try {
      data = r.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException {
      data = null;
    }
    if (r.statusCode < 300) return data;
    throw ApiError(
      data is Map && data['detail'] is String
          ? data['detail']
          : 'Algo salió mal. Inténtalo de nuevo.',
      r.statusCode,
    );
  }

  /// Files come as an address of this server or as a whole one.
  static String? url(String? path) => path == null
      ? null
      : path.startsWith('/')
      ? Config.api + path
      : path;
}
