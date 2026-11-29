import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/sleep/data/sleep_repository.dart';

final sleepRepositoryProvider = Provider(
  (ref) => SleepRepository(ref.watch(databaseProvider)),
);
final sleepSessionsProvider = StreamProvider(
  (ref) => ref.watch(sleepRepositoryProvider).watch(),
);
