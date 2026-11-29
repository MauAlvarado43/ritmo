import 'package:drift/drift.dart';
import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/features/wear/domain/wear_daily_record.dart';

class WearDailyRepository {
  WearDailyRepository(this.db);
  final AppDatabase db;
  Future<String> accept(WearDailyRecord record) => db.transaction(() async {
    final prior = await (db.select(
      db.wearReceipts,
    )..where((r) => r.id.equals(record.id))).getSingleOrNull();
    if (prior != null) {
      if (prior.kind != 'daily' || prior.sha256 != record.hash) {
        WearDailyRecord.invalid();
      }
      return 'applied';
    }
    final data = record.data;
    switch (record.type) {
      case 'water':
        if (await (db.select(
              db.waterEntries,
            )..where((r) => r.id.equals(record.id))).getSingleOrNull() !=
            null) {
          WearDailyRecord.invalid();
        }
        await db
            .into(db.waterEntries)
            .insert(
              WaterEntriesCompanion.insert(
                id: record.id,
                performedOn: record.day,
                minuteOfDay: record.minute,
                amountMl: data['amountMl'] as int,
                createdAtMs: record.time,
              ),
            );
      case 'body':
        if (await (db.select(
              db.bodyMeasurements,
            )..where((r) => r.id.equals(record.id))).getSingleOrNull() !=
            null) {
          WearDailyRecord.invalid();
        }
        await db
            .into(db.bodyMeasurements)
            .insert(
              BodyMeasurementsCompanion.insert(
                id: record.id,
                performedOn: record.day,
                minuteOfDay: Value(record.minute),
                weightGrams: Value(data['weightGrams'] as int),
                waistMm: Value(data['waistMm'] as int),
                notes: 'Registro desde tu reloj',
                createdAtMs: record.time,
                updatedAtMs: record.time,
              ),
            );
      case 'meal':
        if (await (db.select(
              db.mealEntries,
            )..where((r) => r.id.equals(record.id))).getSingleOrNull() !=
            null) {
          WearDailyRecord.invalid();
        }
        await db
            .into(db.mealEntries)
            .insert(
              MealEntriesCompanion.insert(
                id: record.id,
                performedOn: record.day,
                minuteOfDay: Value(record.minute),
                name: data['name'] as String,
                description: data['description'] as String,
                kcal: data['kcal'] as int,
                mealType: data['mealType'] as String,
                status: 'eaten',
                menuId: Value(data['menuId'] as String?),
                createdAtMs: record.time,
                componentsJson: Value(data['componentsJson'] as String),
              ),
            );
    }
    await db
        .into(db.wearReceipts)
        .insert(
          WearReceiptsCompanion.insert(
            id: record.id,
            revision: 1,
            payloadJson: record.payload,
            sha256: record.hash,
            state: 'applied',
            kind: 'daily',
          ),
        );
    return 'applied';
  });
}
