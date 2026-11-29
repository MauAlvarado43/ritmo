import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

const _storageChannel = MethodChannel('dev.localfirst.fitness/storage');

/// Keep domain data outside Android's automatic backup/transfer datasets.
Future<Directory> getPrivateDatabaseDirectory() async {
  if (!Platform.isAndroid) return getApplicationSupportDirectory();
  final path = await _storageChannel.invokeMethod<String>(
    'getNoBackupDirectory',
  );
  if (path == null || path.isEmpty) {
    throw StateError('Android no devolvió una ubicación privada para SQLite.');
  }
  return Directory(path);
}
