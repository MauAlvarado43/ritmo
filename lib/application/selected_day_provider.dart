import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedDay extends Notifier<DateTime> {
  @override
  DateTime build() {
    final d = DateTime.now();
    return DateTime(d.year, d.month, d.day);
  }

  void select(DateTime d) => state = DateTime(d.year, d.month, d.day);
}

final selectedDayProvider = NotifierProvider<SelectedDay, DateTime>(
  SelectedDay.new,
);
