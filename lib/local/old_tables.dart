import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/format.dart';

typedef Row = Map<String, Object?>;

/// The database of Ritmo 0.8 and earlier, open to read. It is a copy: the original file is not touched.
class OldTables {
  OldTables._(this._db, this._folder, this._names);
  final Database _db;
  final Directory _folder;
  final Set<String> _names;

  static Future<OldTables> open(File original) async {
    final folder = await Directory.systemTemp.createTemp('ritmo-old'),
        copy = p.join(folder.path, 'old.sqlite');
    // What was not yet in the main file is in the write-ahead log.
    for (final end in ['', '-wal', '-shm']) {
      final part = File(original.path + end);
      if (await part.exists()) await part.copy(copy + end);
    }
    final db = await openDatabase(copy, singleInstance: false);
    final names = await db.query('sqlite_master', columns: ['name'], where: "type = 'table'");
    return OldTables._(db, folder, {for (final r in names) '${r['name']}'});
  }

  /// Nothing if that version did not have the table.
  Future<List<Row>> all(String table, {String? where, String? by}) async =>
      _names.contains(table) ? await _db.query(table, where: where, orderBy: by) : const [];

  Future<void> close() async {
    await _db.close();
    await _folder.delete(recursive: true);
  }
}

// ---- its units

int? whole(Object? v) => (v as num?)?.toInt();

DateTime moment(Object? ms) => DateTime.fromMillisecondsSinceEpoch(whole(ms)!);

/// From thousandths: of a gram, of a kilo.
double thousandths(Object? v) => v == null ? 0 : whole(v)! / 1000;

double kilos(Object? grams) => double.parse(thousandths(grams).toStringAsFixed(1));

/// Older rows only have grams.
num? pounds(Object? thousandthsOfPound, [Object? grams]) {
  final v = thousandthsOfPound != null
      ? thousandths(thousandthsOfPound)
      : grams == null
      ? 0
      : whole(grams)! / 453.59237;
  return v <= 0 ? null : double.parse(v.toStringAsFixed(1));
}

/// Something logged for another day carries that day apart from the hour it was written.
DateTime onDay(DateTime written, Object? day) =>
    day == null || '$day'.isEmpty || iso(written) == '$day'
    ? written
    : parseDay('$day').add(Duration(hours: written.hour, minutes: written.minute));
