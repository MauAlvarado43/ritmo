import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/domain/failures.dart';

class WaterRepository {
  WaterRepository(this.db, {DateTime Function()? clock})
    : now = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() now;
  Stream<List<WaterEntry>> watch() =>
      (db.select(db.waterEntries)..orderBy([
            (w) => OrderingTerm.desc(w.performedOn),
            (w) => OrderingTerm.desc(w.minuteOfDay),
          ]))
          .watch();
  Future<void> save(String day, int ml, {int? minute, String? id}) async {
    parseDay(day);
    final time = now(), minutes = minute ?? now().hour * 60 + now().minute;
    if (ml < 1 || ml > 10000 || minutes < 0 || minutes > 1439) {
      throw const AppFailure('Agua: 1–10000 ml y una hora válida.');
    }
    final old = id == null
        ? null
        : await (db.select(
            db.waterEntries,
          )..where((w) => w.id.equals(id))).getSingleOrNull();
    if (id != null && old == null) {
      throw const AppFailure('Este registro ya no existe.');
    }
    await db
        .into(db.waterEntries)
        .insertOnConflictUpdate(
          WaterEntriesCompanion.insert(
            id: id ?? const Uuid().v4(),
            performedOn: day,
            minuteOfDay: minutes,
            amountMl: ml,
            createdAtMs: old?.createdAtMs ?? time.millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> remove(String id) async {
    await (db.delete(db.waterEntries)..where((w) => w.id.equals(id))).go();
  }
}
