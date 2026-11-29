import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/pulse/data/pulse_repository.dart';

final pulseRepositoryProvider = Provider(
  (ref) => PulseRepository(ref.watch(databaseProvider)),
);
final pulseProvider = StreamProvider<HeartSample?>(
  (ref) => ref.watch(pulseRepositoryProvider).watchLatestPulse(),
);
typedef PulseActivity = ({String kind, String id});
final activityPulseSamplesProvider =
    StreamProvider.family<List<HeartSample>, PulseActivity>(
      (ref, a) =>
          ref.watch(pulseRepositoryProvider).watchActivity(a.kind, a.id),
    );
