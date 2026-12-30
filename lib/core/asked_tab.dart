import 'package:flutter/foundation.dart';

/// Which tab to show, asked from outside the home: a card of the day or a reminder.
final askedTab = ValueNotifier<int?>(null);

/// The tabs of whoever trains, in order.
abstract final class MemberTab {
  static const today = 0, train = 1, body = 2, food = 3, progress = 4;
}
