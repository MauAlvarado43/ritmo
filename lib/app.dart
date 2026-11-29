import 'package:flutter/material.dart';
import 'package:fitness_local_first/features/wear/application/wear_sync.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_local_first/app/router.dart';
import 'package:fitness_local_first/app/theme.dart';
import 'package:fitness_local_first/features/running/application/run_tracker.dart';
import 'package:fitness_local_first/features/sleep/application/sleep_sync.dart';
import 'package:fitness_local_first/features/pulse/application/activity_pulse.dart';
import 'package:fitness_local_first/features/reminders/application/providers.dart';
import 'package:fitness_local_first/platform/reminders.dart';
import 'package:fitness_local_first/application/selected_day_provider.dart';

class FitnessApp extends ConsumerStatefulWidget {
  const FitnessApp({super.key});
  @override
  ConsumerState<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends ConsumerState<FitnessApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AndroidReminderScheduler.listenForLaunch(openReminder);
    Future.microtask(() async {
      if (mounted) ref.read(sleepSyncProvider.notifier).check();
      final route = await AndroidReminderScheduler.takeLaunchRoute();
      if (route != null && mounted) openReminder(route);
    });
  }

  void openReminder(String route) {
    if (!mounted) return;
    ref.read(selectedDayProvider.notifier).select(DateTime.now());
    ref.read(routerProvider).go(route);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(sleepSyncProvider.notifier).check();
      ref.read(pulseSyncProvider.notifier).pull();
      ref.read(wearSyncProvider.notifier).sync();
      ref.read(reminderSyncProvider.notifier).refresh();
      ref.invalidate(reminderAccessProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AndroidReminderScheduler.stopListening();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(runTrackerProvider);
    ref.watch(activityPulseProvider);
    ref.watch(wearSyncProvider);
    ref.watch(reminderSyncProvider);
    return MaterialApp.router(
      title: 'Ritmo',
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
