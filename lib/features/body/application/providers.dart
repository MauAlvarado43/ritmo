import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/body/data/body_repository.dart';

final bodyRepositoryProvider = Provider(
  (ref) => BodyRepository(ref.watch(databaseProvider)),
);
final bodyMeasurementsProvider = StreamProvider(
  (ref) => ref.watch(bodyRepositoryProvider).watch(),
);
