import 'package:fitness_local_first/data/app_database.dart';
import 'package:drift/drift.dart';
import 'package:fitness_local_first/features/home/domain/daily_summary.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';

class DailySummaryRepository {
  DailySummaryRepository(this.db);
  final AppDatabase db;
  Stream<DailySummary> watch(String day) => db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.workoutSessions,
          db.sessionExercises,
          db.workoutSets,
          db.runSessions,
        },
      )
      .watch()
      .asyncMap((_) => load(day));
  Future<DailySummary> load(String day) => db.transaction(() async {
    final records = await (db.select(
      db.workoutSessions,
    )..where((s) => s.performedOn.equals(day) & s.deletedAtMs.isNull())).get();
    final workouts = await Future.wait(
      records.map((r) => WorkoutRepository(db).getWorkout(r.id)),
    );
    final runs = await (db.select(
      db.runSessions,
    )..where((r) => r.performedOn.equals(day) & r.deletedAtMs.isNull())).get();
    return DailySummary(workouts.nonNulls.toList(), runs);
  });
}
