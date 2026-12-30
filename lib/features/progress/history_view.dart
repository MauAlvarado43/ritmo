import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../running/run_detail.dart';
import '../running/running.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({
    super.key,
    required this.month,
    required this.onMonth,
    required this.days,
    required this.workouts,
    required this.runs,
    required this.open,
  });
  final DateTime month;
  final ValueChanged<DateTime> onMonth;
  final Set<String> days;
  final List<Doc> workouts, runs;
  final ValueChanged<Doc> open;
  @override
  Widget build(BuildContext context) {
    final k = context.skin,
        last = DateTime(month.year, month.month + 1, 0).day,
        lead = month.weekday - 1,
        now = DateTime(today.year, today.month) == month;
    final list =
        [
            for (final w in workouts) (at(w['started_at']), w, false),
            for (final r in runs) (at(r['started_at']), r, true),
          ].where((x) => x.$1.year == month.year && x.$1.month == month.month).toList()
          ..sort((a, b) => b.$1.compareTo(a.$1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Mes anterior',
              icon: const Icon(Icons.chevron_left),
              onPressed: () => onMonth(DateTime(month.year, month.month - 1)),
            ),
            Expanded(
              child: Text(
                monthName(month),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: 'Mes siguiente',
              icon: const Icon(Icons.chevron_right),
              onPressed: now ? null : () => onMonth(DateTime(month.year, month.month + 1)),
            ),
          ],
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            for (final l in dayLetters)
              Center(
                child: Text(l, style: TextStyle(fontSize: 14, color: k.muted)),
              ),
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var d = 1; d <= last; d++)
              Builder(
                builder: (_) {
                  final day = DateTime(month.year, month.month, d),
                      on = days.contains(iso(day)),
                      isNow = iso(day) == iso(today);
                  return Semantics(
                    label: '$d${on ? ', entrenaste' : ''}',
                    excludeSemantics: true,
                    child: Center(
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: on ? k.brand : null,
                          border: isNow && !on ? Border.all(color: k.accent, width: 2) : null,
                        ),
                        child: Text(
                          '$d',
                          style: TextStyle(
                            fontWeight: on || isNow ? FontWeight.w600 : FontWeight.w400,
                            color: on ? k.onBrand : k.ink,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (list.isEmpty) const EmptyState(Icons.event_busy_outlined, 'Nada este mes'),
        for (final (d, x, isRun) in list)
          ListRow(
            onTap: () => isRun ? push(context, RunDetailScreen(x)) : open(x),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Column(
                    children: [
                      Text('${d.day}', style: numStyle(24, color: k.ink)),
                      Text(
                        dayShort[d.weekday - 1].toLowerCase(),
                        style: TextStyle(fontSize: 14, color: k.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRun
                            ? 'Carrera de ${number((x['meters'] as num) / 1000, 2)} km'
                            : '${x['name']}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        [
                          duration((x['seconds'] as num? ?? 0).toInt()),
                          if (x['source'] == 'watch') 'desde el reloj',
                          if (isRun) pace(x),
                        ].join(' · '),
                        style: TextStyle(color: k.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: k.muted),
              ],
            ),
          ),
      ],
    );
  }
}
