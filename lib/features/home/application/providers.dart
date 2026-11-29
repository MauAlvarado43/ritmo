import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/features/home/data/daily_summary_repository.dart';

final dailySummaryRepositoryProvider = Provider(
  (ref) => DailySummaryRepository(ref.watch(databaseProvider)),
);
final dailySummaryProvider = StreamProvider.autoDispose.family(
  (ref, String day) => ref.watch(dailySummaryRepositoryProvider).watch(day),
);
