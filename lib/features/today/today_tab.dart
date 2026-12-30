import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../ui/theme/skin.dart';
import '../coaching/coach_requests.dart';
import 'day_cards.dart';
import 'today_header.dart';

class TodayTab extends LiveWidget {
  const TodayTab({super.key});

  static Future<void> _refresh() async {
    await store.sync().catchError((_) {});
    await devices.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now(), problem = store.syncProblem;
    final night = store.nights.where((n) => daysBetween(at(n['ended_at']), now) == 0).firstOrNull;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          TodayHeader(now),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Column(
              children: [
                const CoachRequests(),
                if (night != null) ...[SleepCard(night), const SizedBox(height: 14)],
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: FoodCard()),
                    SizedBox(width: 14),
                    Expanded(child: StepsCard()),
                  ],
                ),
                const SizedBox(height: 14),
                const WaterCard(),
                if (problem != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text(problem, style: TextStyle(color: context.skin.danger)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
