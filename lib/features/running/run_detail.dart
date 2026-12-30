import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/stat_value.dart';
import 'route_shape.dart';
import 'running.dart';

class RunDetailScreen extends StatelessWidget {
  const RunDetailScreen(this.run, {super.key, this.mine = true});
  final Doc run;
  final bool mine;
  @override
  Widget build(BuildContext context) => Screen(
    title: '${number((run['meters'] as num) / 1000, 2)} km',
    actions: [
      if (mine)
        MoreMenu([
          MenuAction(Icons.delete_outline, 'Eliminar carrera', () async {
            if (await confirm(
                  context,
                  title: '¿Eliminar esta carrera?',
                  text: 'Deja de contar en tu progreso.',
                  action: 'Eliminar carrera',
                ) &&
                context.mounted) {
              Navigator.pop(context);
              await store.remove('runs', run['id']);
            }
          }, danger: true),
        ]),
    ],
    children: [
      Text(fullDate(at(run['started_at'])), style: TextStyle(color: context.skin.muted)),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(child: StatValue(stopwatch(run['seconds']), 'tiempo')),
          Expanded(child: StatValue(pace(run).replaceAll(' /km', ''), 'min por km')),
          if (run['avg_hr'] != null)
            Expanded(child: StatValue('${run['avg_hr']}', 'lpm en promedio')),
        ],
      ),
      if ((run['route'] as List? ?? []).length > 3)
        Padding(
          padding: const EdgeInsets.only(top: 22),
          child: SizedBox(height: 320, child: RouteShape(run['route'])),
        ),
    ],
  );
}
