import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/workout.dart';
import 'package:fitness_local_first/features/workouts/data/workout_repository.dart';
import 'package:fitness_local_first/features/workouts/data/training_guide_repository.dart';

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(ref.watch(databaseProvider)),
);
final historyProvider = StreamProvider<List<WorkoutSummary>>(
  (ref) => ref.watch(workoutRepositoryProvider).watchHistory(),
);
final activeWorkoutProvider = StreamProvider<String?>(
  (ref) => ref.watch(workoutRepositoryProvider).watchActiveId(),
);
final workoutProvider = StreamProvider.autoDispose.family<Workout?, String>(
  (ref, id) => ref.watch(workoutRepositoryProvider).watchWorkout(id),
);
final catalogProvider = StreamProvider<List<ExerciseCatalogData>>(
  (ref) => ref.watch(workoutRepositoryProvider).watchCatalog(),
);
final trainingGuideRepositoryProvider = Provider(
  (ref) => TrainingGuideRepository(ref.watch(databaseProvider)),
);
final trainingGuideProvider = StreamProvider.autoDispose.family(
  (ref, String id) => ref.watch(trainingGuideRepositoryProvider).watch(id),
);
