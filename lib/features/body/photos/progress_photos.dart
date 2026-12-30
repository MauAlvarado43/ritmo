import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../core/config.dart';
import '../../../core/format.dart';
import '../../../data/store/store.dart';
import '../../../domain/doc.dart';
import '../../../ui/widgets/cached_image.dart';

/// The poses, and how they are called.
const poses = {'front': 'Frente', 'side': 'Lado', 'back': 'Espalda'};

/// Progress photos: on the phone, and in the account when there is one. Nobody else sees them.
abstract final class ProgressPhotos {
  static const _path = '/me/progress-photos';

  /// Of a pose, from the oldest to the newest.
  static List<Doc> of(String pose) =>
      [
          ...store.list('photos'),
          for (final p in store.kept(_path) as List? ?? []) Doc.from(p),
        ].where((x) => x['pose'] == pose).toList()
        ..sort((a, b) => '${a['day']}'.compareTo('${b['day']}'));

  /// There are some that have not reached the account.
  static bool get waiting => !Config.local && store.list('photos').isNotEmpty;

  static Future<void> add(String pose, String path) async {
    final folder = await Directory(p.join(store.files.path, 'photos')).create(recursive: true);
    final id = newId(), kept = p.join(folder.path, '$id.jpg');
    await File(path).copy(kept);
    await store.put('photos', id, {'day': iso(today), 'pose': pose, 'file': kept});
    await sync();
  }

  static Future<void> remove(Doc photo) async {
    if (photo['file'] != null) return _forget(photo);
    await store.api.call('DELETE', '$_path/${photo['id']}');
    await store.remote(_path);
  }

  /// With a server: sends the ones taken without a connection, then asks for the list.
  static Future<void> sync() async {
    if (Config.local) return;
    try {
      for (final photo in store.list('photos')) {
        await store.api.upload(
          _path,
          File(photo['file']),
          fields: {'day': photo['day'], 'pose': photo['pose']},
        );
        await _forget(photo);
      }
      await store.remote(_path);
    } catch (_) {
      // They wait on the phone.
    }
  }

  static Future<void> _forget(Doc photo) async {
    await store.remove('photos', photo['id']);
    final file = File(photo['file']);
    await file.delete().catchError((_) => file);
  }
}

/// One of them, from wherever it is.
class ProgressPhoto extends StatelessWidget {
  const ProgressPhoto(this.photo, {super.key});
  final Doc photo;

  @override
  Widget build(BuildContext context) => photo['file'] != null
      ? Image.file(File(photo['file']), fit: BoxFit.cover, cacheWidth: 900)
      : CachedImage('${photo['url']}');
}
