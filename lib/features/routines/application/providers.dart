import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';
import 'package:fitness_local_first/features/routines/data/routine_repository.dart';

final routineRepositoryProvider = Provider(
  (ref) => RoutineRepository(
    ref.watch(databaseProvider),
    ref.watch(workoutRepositoryProvider),
  ),
);
final routinesProvider = StreamProvider(
  (ref) => ref.watch(routineRepositoryProvider).watch(),
);
