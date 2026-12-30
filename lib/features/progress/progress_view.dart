import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../domain/strength.dart';
import '../../ui/body/body_map.dart';
import '../../ui/charts/chart.dart';
import '../../ui/charts/sparkline.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/section_title.dart';

/// Strength, consistency and which muscles have worked. The coach sees the same of each student.
class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.workouts,
    required this.sets,
    required this.goal,
    this.sex,
    this.lift,
    required this.onLift,
  });
  final List<Doc> workouts, sets;
  final num goal;
  final String? sex, lift;
  final ValueChanged<String?> onLift;
  @override
  Widget build(BuildContext context) {
    final k = context.skin,
        lifts = strength(sets),
        l = lifts.where((x) => x.id == lift).firstOrNull ?? lifts.firstOrNull,
        since = addDays(today, -27),
        recent = sets.where((s) => !at(s['done_at']).isBefore(since)),
        load = muscleLoad(recent),
        start = addDays(monday(today), -49);
    final weeks = [for (var i = 0; i < 8; i++) addDays(start, i * 7)],
        idle = muscles.keys.where((m) => !load.containsKey(m) && m != 'neck' && m != 'tibialis');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (l != null) ...[
          Text(
            l.gain > 0 ? '${number(l.gain)} lb más en ${l.name.toLowerCase()}' : l.name,
            style: numStyle(26, color: k.ink),
          ),
          const SizedBox(height: 10),
          Chart(
            [for (final (d, v) in l.points) ChartPoint(shortDate(d), v.roundToDouble())],
            line: true,
            height: 200,
            label: 'Máximo estimado en ${l.name}',
            format: (v) => '${number(v)} lb',
          ),
          Text(
            'Máximo estimado para una repetición.',
            style: TextStyle(fontSize: 14, color: k.muted),
          ),
          const SizedBox(height: 12),
          for (final x in lifts.take(6))
            ListRow(
              onTap: () => onLift(x.id),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: 28,
                    color: x.id == l.id ? k.accent : Colors.transparent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      x.name,
                      style: TextStyle(
                        fontWeight: x.id == l.id ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  Sparkline([for (final p in x.points) p.$2]),
                  SizedBox(
                    width: 76,
                    child: Text(
                      '${x.gain > 0
                          ? '+'
                          : x.gain < 0
                          ? '−'
                          : ''}${number(x.gain.abs())} lb',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
        const SectionTitle('Entrenamientos por semana'),
        Chart(
          [
            for (final w in weeks)
              ChartPoint(
                shortDate(w),
                workouts
                    .where((x) {
                      final d = at(x['started_at']);
                      return !d.isBefore(w) && d.isBefore(addDays(w, 7));
                    })
                    .length
                    .toDouble(),
                full: 'semana del ${shortDate(w)}',
              ),
          ],
          goal: goal.toDouble(),
          label: 'Entrenamientos por semana',
          format: number,
        ),
        SectionTitle(
          'Lo que has trabajado',
          aside: Text('28 días', style: TextStyle(color: k.muted)),
        ),
        BodyPair(load, sex: sex ?? 'm', width: 280),
        if (idle.isNotEmpty && idle.length < 9)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              'Sin trabajar: ${muscleNames(idle).toLowerCase()}.',
              style: TextStyle(color: k.muted),
            ),
          ),
      ],
    );
  }
}
