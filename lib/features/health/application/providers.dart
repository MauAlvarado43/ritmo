import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/data/app_database.dart';
import 'package:fitness_local_first/data/database_provider.dart';
import 'package:fitness_local_first/domain/health_access.dart';
import 'package:fitness_local_first/features/health/data/health_repository.dart';
import 'package:fitness_local_first/features/health/domain/dashboard.dart';
import 'package:fitness_local_first/platform/health_connect.dart';

final healthRepositoryProvider = Provider(
  (ref) => HealthRepository(ref.watch(databaseProvider)),
);
final healthLastJobProvider = StreamProvider(
  (ref) => ref.watch(healthRepositoryProvider).watchLastJob(),
);
typedef HealthWindow = ({DateTime start, DateTime end});
final healthDashboardProvider =
    StreamProvider.family<HealthDashboard, HealthWindow>(
      (ref, w) =>
          ref.watch(healthRepositoryProvider).watchDashboard(w.start, w.end),
    );
final healthRecentProvider =
    StreamProvider.family<List<HealthRecord>, HealthWindow>(
      (ref, w) =>
          ref.watch(healthRepositoryProvider).watchRecent(w.start, w.end),
    );

final healthSourceProvider = Provider<HealthSource>(
  (ref) => AndroidHealthSource(),
);
