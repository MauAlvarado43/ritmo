import 'package:flutter/services.dart';

import '../core/asked_tab.dart';
import '../data/store/store.dart';

const _alarms = MethodChannel('dev.localfirst.fitness/reminders');

/// What it reminds of, when it does unless one chooses another hour, and the tab where that is logged.
enum Reminder {
  workout('Entrenar', 18 * 60, MemberTab.train),
  food('Anotar comida', 21 * 60, MemberTab.food),
  water('Tomar agua', 12 * 60, MemberTab.today),
  weight('Medirme', 8 * 60, MemberTab.body);

  const Reminder(this.label, this._usual, this._tab);
  final String label;
  final int _usual, _tab;

  Map? get _saved => store.value<Map>('reminders')?[name] as Map?;
  bool get on => _saved?['on'] == true;

  /// Of the day.
  int get minute => _saved?['minute'] as int? ?? _usual;

  /// Gives false if the phone does not let the app notify.
  Future<bool> turn({required bool on}) async {
    if (on && await _alarms.invokeMethod<bool>('requestPermission') != true) return false;
    await _save(on, minute);
    return true;
  }

  Future<void> move(int minute) => _save(on, minute);

  Future<void> _save(bool on, int minute) async {
    await store.set('reminders', {
      ...?store.value<Map>('reminders'),
      name: {'on': on, 'minute': minute},
    });
    await schedule();
  }

  /// Hands them all to the phone. Again on every start: closing the app by force takes the alarms away.
  static Future<void> schedule() => _alarms.invokeMethod('configure', [
    for (final r in values) {'id': r.name, 'enabled': r.on, 'minuteOfDay': r.minute},
  ]);

  /// Takes one to where the reminder that was touched is logged, now or if it opened the app.
  static Future<void> listen() async {
    _alarms.setMethodCallHandler((call) async {
      if (call.method == 'openReminder') _open(call.arguments);
    });
    try {
      _open(await _alarms.invokeMethod<String>('takeLaunch'));
      if (store.value('reminders') != null) await schedule();
    } on PlatformException {
      // A reminder that fails does not keep the app from opening.
    } on MissingPluginException {
      // Tests.
    }
  }

  static void _open(Object? id) {
    final asked = values.where((r) => r.name == id).firstOrNull;
    if (asked != null) askedTab.value = asked._tab;
  }
}
