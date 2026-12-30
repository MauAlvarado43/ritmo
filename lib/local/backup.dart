import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format.dart';
import '../data/api_error.dart';
import '../data/store/store.dart';
import '../domain/doc.dart';
import 'merged_exercises.dart';

const _kinds = [
  'workouts',
  'sets',
  'runs',
  'meals',
  'water',
  'measurements',
  'sleep',
  'steps',
  'routines',
  'diets',
  'exercises',
  'foods',
  'photos',
];
const _settings = ['me', 'color', 'theme', 'reminders'];

/// Where a file from a backup goes. Only its name is used, never a path that comes in it.
String _placeOf(String name) =>
    p.join(store.files.path, name.endsWith('.jpg') ? 'photos' : 'clips', p.basename(name));

/// One file with everything, videos and photos included, to keep wherever one wants.
Future<File> writeBackup(Directory where) async {
  final out = File(p.join(where.path, 'ritmo-${iso(today)}.ritmo'));
  final data = {
    'app': 'ritmo',
    'version': 1,
    'made_at': stamp(DateTime.now()),
    'docs': {for (final k in _kinds) k: store.list(k)},
    'settings': {for (final k in _settings) k: ?store.value(k)},
    'files': await _files(),
  };
  return out.writeAsBytes(gzip.encode(utf8.encode(jsonEncode(data))));
}

Future<Map<String, String>> _files() async {
  final result = <String, String>{};
  for (final doc in [...store.list('exercises'), ...store.list('photos')]) {
    final file = doc['file'] == null ? null : File(doc['file']);
    if (file == null || !await file.exists()) continue;
    result[p.basename(file.path)] = base64Encode(await file.readAsBytes());
  }
  return result;
}

Future<void> shareBackup() async {
  final file = await writeBackup(await getTemporaryDirectory());
  final result = await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: 'application/octet-stream')]),
  );
  if (result.status == ShareResultStatus.success) {
    await store.set('backup_at', stamp(DateTime.now()));
  }
}

Future<Map> _read(File file) async {
  try {
    final data = jsonDecode(utf8.decode(gzip.decode(await file.readAsBytes()))) as Map;
    if (data['app'] != 'ritmo' || data['version'] != 1) throw const FormatException();
    return data;
  } catch (_) {
    throw ApiError('Ese archivo no es un respaldo de Ritmo.', 422);
  }
}

/// Adds what a backup has to what there is. If something is in both, the one of the backup stays.
Future<void> restoreFrom(File file) async {
  final data = await _read(file);
  for (final MapEntry(key: name, value: bytes) in (data['files'] as Map).entries) {
    final place = File(_placeOf('$name'));
    await place.create(recursive: true);
    await place.writeAsBytes(base64Decode(bytes));
  }
  for (final kind in _kinds) {
    for (final raw in (data['docs'] as Map)[kind] as List? ?? []) {
      final doc = Doc.from(raw);
      if (doc['file'] != null) doc['file'] = _placeOf('${doc['file']}');
      await store.put(kind, '${doc['id']}', doc, quiet: true);
    }
  }
  for (final MapEntry(:key, :value) in (data['settings'] as Map).entries) {
    await store.set('$key', value);
  }
  // One from before may have exercises that the catalog no longer has.
  await mergeExercises(store);
  await store.set('welcome', null);
  store.touch();
}
