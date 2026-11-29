import 'dart:io';

import 'package:flutter/services.dart';
import 'package:fitness_local_first/features/reminders/domain/reminder.dart';

abstract interface class ReminderScheduler {
  Future<ReminderAccess> status();
  Future<bool> requestPermission();
  Future<void> configure(List<DailyReminder> reminders);
  Future<void> openSettings();
  Future<void> sendTest(ReminderKind kind);
}

class AndroidReminderScheduler implements ReminderScheduler {
  static const channel = MethodChannel('dev.localfirst.fitness/reminders');
  @override
  Future<ReminderAccess> status() async {
    if (!Platform.isAndroid) {
      return const ReminderAccess(available: false, allowed: false);
    }
    final allowed = await channel.invokeMethod<bool>('status') ?? false;
    return ReminderAccess(available: true, allowed: allowed);
  }

  @override
  Future<bool> requestPermission() async =>
      Platform.isAndroid &&
      (await channel.invokeMethod<bool>('requestPermission') ?? false);
  @override
  Future<void> configure(List<DailyReminder> reminders) async {
    if (Platform.isAndroid) {
      await channel.invokeMethod<void>(
        'configure',
        reminders.map((r) => r.toPlatform()).toList(),
      );
    }
  }

  @override
  Future<void> openSettings() async {
    if (Platform.isAndroid) await channel.invokeMethod<void>('openSettings');
  }

  @override
  Future<void> sendTest(ReminderKind kind) async {
    if (Platform.isAndroid) {
      await channel.invokeMethod<void>('sendTest', kind.id);
    }
  }

  static void listenForLaunch(void Function(String route) onLaunch) {
    if (!Platform.isAndroid) return;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'openReminder' && call.arguments is String) {
        final id = call.arguments as String;
        final kind = ReminderKind.values.where((k) => k.id == id).firstOrNull;
        if (kind != null) onLaunch(kind.route);
      }
    });
  }

  static Future<String?> takeLaunchRoute() async {
    if (!Platform.isAndroid) return null;
    final id = await channel.invokeMethod<String>('takeLaunch');
    return ReminderKind.values.where((k) => k.id == id).firstOrNull?.route;
  }

  static void stopListening() {
    if (Platform.isAndroid) channel.setMethodCallHandler(null);
  }
}
