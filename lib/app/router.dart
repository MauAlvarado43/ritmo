import 'package:fitness_local_first/features/routines/presentation/routine_detail_screen.dart';
import 'package:fitness_local_first/features/workouts/presentation/training_screen.dart';
import 'package:fitness_local_first/features/health/presentation/health_overview_screen.dart';
import 'package:fitness_local_first/features/sleep/presentation/sleep_screen.dart';
import 'package:fitness_local_first/features/settings/presentation/settings_screen.dart';
import 'package:fitness_local_first/features/reminders/presentation/reminders_screen.dart';
import 'package:fitness_local_first/features/home/presentation/home_screen.dart';
import 'package:fitness_local_first/features/home/presentation/activity_day_screen.dart';
import 'package:fitness_local_first/features/running/presentation/run_detail_screen.dart';
import 'package:fitness_local_first/domain/dates.dart';
import 'package:fitness_local_first/features/body/presentation/body_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fitness_local_first/features/calendar/presentation/calendar_screen.dart';
import 'package:fitness_local_first/features/health/presentation/health_screen.dart';
import 'package:fitness_local_first/features/nutrition/presentation/meals_screen.dart';
import 'package:fitness_local_first/features/running/presentation/running_screen.dart';
import 'package:fitness_local_first/features/statistics/presentation/statistics_screen.dart';
import 'package:fitness_local_first/features/workouts/presentation/history_screen.dart';
import 'package:fitness_local_first/features/workouts/presentation/workout_screen.dart';
import 'package:fitness_local_first/features/routines/presentation/routines_screen.dart';
import 'package:fitness_local_first/features/hydration/presentation/water_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/routines', builder: (_, _) => const RoutinesScreen()),
      GoRoute(
        path: '/routines/:id',
        builder: (_, state) =>
            RoutineDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/activities',
        builder: (_, state) => ActivityDayScreen(
          day: state.uri.queryParameters['day'] ?? dateKey(DateTime.now()),
        ),
      ),
      GoRoute(path: '/water', builder: (_, _) => const WaterScreen()),
      GoRoute(
        path: '/runs/:id',
        builder: (_, state) => RunDetailScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/calendar', builder: (_, _) => const CalendarScreen()),
      GoRoute(path: '/running', builder: (_, _) => const RunningScreen()),
      GoRoute(path: '/meals', builder: (_, _) => const MealsScreen()),
      GoRoute(path: '/stats', builder: (_, _) => const StatisticsScreen()),
      GoRoute(path: '/health', builder: (_, _) => const HealthOverviewScreen()),
      GoRoute(
        path: '/health/import',
        builder: (_, state) => HealthScreen(
          initialKinds: state.uri.queryParameters['category'] == 'sleep'
              ? const {'sleep'}
              : null,
        ),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/settings/reminders',
        builder: (_, _) => const RemindersScreen(),
      ),
      GoRoute(path: '/sleep', builder: (_, _) => const SleepScreen()),
      GoRoute(path: '/body', builder: (_, _) => const BodyScreen()),
      GoRoute(path: '/training', builder: (_, _) => const TrainingScreen()),
      GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
      GoRoute(
        path: '/',
        builder: (_, _) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'workouts/:id',
            builder: (_, state) =>
                WorkoutScreen(id: state.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
