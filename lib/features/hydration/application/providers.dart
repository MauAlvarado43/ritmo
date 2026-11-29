import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/hydration/data/water_repository.dart';

final waterRepositoryProvider = Provider(
  (ref) => WaterRepository(ref.watch(databaseProvider)),
);
final waterEntriesProvider = StreamProvider(
  (ref) => ref.watch(waterRepositoryProvider).watch(),
);
