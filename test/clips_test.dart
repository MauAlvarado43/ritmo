import 'dart:convert';
import 'dart:io';

import 'package:fitness_local_first/core/clips.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every exercise of the catalog has its own animation, and no two are the same', () {
    final catalog = jsonDecode(File('assets/data/catalog.json').readAsStringSync()) as List;
    expect(clips, {for (final e in catalog) e['slug']});
    final files = Directory('assets/clips').listSync().cast<File>();
    expect(
      {for (final f in files) f.uri.pathSegments.last},
      {
        for (final c in clips) ...['$c.mp4', '$c.webp'],
      },
    );
    final videos = [
      for (final f in files)
        if (f.path.endsWith('.mp4')) base64.encode(f.readAsBytesSync()),
    ];
    expect(videos.toSet(), hasLength(videos.length));
  });
}
