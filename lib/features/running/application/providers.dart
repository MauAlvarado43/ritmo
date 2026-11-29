import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/running.dart';
import 'package:fitness_local_first/features/running/data/running_repository.dart';
import 'package:fitness_local_first/platform/phone_gps.dart';

final runningRepositoryProvider = Provider(
  (ref) => RunningRepository(ref.watch(databaseProvider)),
);
final runsProvider = StreamProvider<List<RunSession>>(
  (ref) => ref.watch(runningRepositoryProvider).watchRuns(),
);
final gpsSourceProvider = Provider<GpsSource>((ref) => PhoneGps());
