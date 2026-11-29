enum ReminderKind {
  food('food', 'Registrar comida', '/meals', 14 * 60),
  water('water', 'Registrar agua', '/water', 16 * 60),
  workout('workout', 'Entrenar', '/training', 18 * 60),
  weight('weight', 'Registrar pesaje y medidas', '/body', 8 * 60);

  const ReminderKind(this.id, this.label, this.route, this.defaultMinute);
  final String id, label, route;
  final int defaultMinute;
}

class DailyReminder {
  const DailyReminder({
    required this.kind,
    required this.enabled,
    required this.minuteOfDay,
  });
  final ReminderKind kind;
  final bool enabled;
  final int minuteOfDay;

  Map<String, Object> toPlatform() => {
    'id': kind.id,
    'enabled': enabled,
    'minuteOfDay': minuteOfDay,
  };
}

class ReminderAccess {
  const ReminderAccess({required this.available, required this.allowed});
  final bool available, allowed;
}
