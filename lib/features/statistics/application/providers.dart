import 'package:fitness_local_first/features/settings/application/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/statistics.dart';
import 'package:fitness_local_first/features/statistics/data/statistics_repository.dart';
import 'package:fitness_local_first/features/workouts/application/providers.dart';

class StatsRange extends Notifier<int> {
  @override
  int build() => ref.watch(
    personalSettingsProvider.select((s) => s.value?.statsDays ?? 30),
  );
  void set(int days) => state = days;
}

final statsRangeProvider = NotifierProvider<StatsRange, int>(StatsRange.new);
final statsProvider = FutureProvider<Stats>((ref) async {
  // Watching data streams invalidates the aggregate when source records change.
  ref.watch(historyProvider);
  ref.watch(workoutRepositoryProvider);
  ref.watch(statsSourceProvider);
  return ref
      .watch(statsRepositoryProvider)
      .load(ref.watch(statsRangeProvider), DateTime.now());
});
final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => StatsRepository(ref.watch(databaseProvider)),
);
final statsSourceProvider = StreamProvider<Object>(
  (ref) => ref.watch(statsRepositoryProvider).watchSourceChanges(),
);
