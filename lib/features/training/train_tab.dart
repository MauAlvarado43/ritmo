import 'package:flutter/material.dart';

import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/empty_state.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/surface_card.dart';
import '../exercises/catalog_screen.dart';
import '../exercises/exercise_form.dart';
import '../exercises/exercise_screen.dart';
import '../routines/routine_editor.dart';
import '../running/run_screen.dart';
import '../session/session.dart';
import '../session/session_screen.dart';
import '../session/start_session.dart';
import 'routine_row.dart';

class TrainTab extends LiveWidget {
  const TrainTab({super.key});
  @override
  Widget build(BuildContext context) {
    final mine = store.myRoutines,
        copied = {for (final r in mine) r['source_id']},
        others = store.templates.where((r) => !copied.contains(r['id'])).toList(),
        k = context.skin,
        active = Session.current;
    return Screen(
      title: 'Entrenar',
      actions: [LinkButton('Nueva rutina', Icons.add, () => push(context, const RoutineEditor()))],
      onRefresh: () => store.sync().catchError((_) {}),
      children: [
        if (active != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: AppButton('Seguir con ${active.name}', Icons.play_arrow, () {
              push(context, const SessionScreen());
            }),
          ),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                Icons.play_arrow,
                'Sin rutina',
                () => startSession(context, null),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                Icons.directions_run,
                'Correr',
                () => push(context, const RunScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                Icons.search,
                'Ejercicios',
                () => push(context, const CatalogScreen()),
              ),
            ),
          ],
        ),
        const SectionTitle('Tus rutinas'),
        if (mine.isEmpty)
          EmptyState(
            Icons.assignment_outlined,
            'Todavía no tienes rutinas',
            action: LinkButton(
              'Crear la primera',
              Icons.add,
              () => push(context, const RoutineEditor()),
            ),
          ),
        for (final r in mine) RoutineRow(r),
        if (others.isNotEmpty) ...[
          SectionTitle(store.coach == null ? 'De tu gimnasio' : 'Para copiar'),
          for (final r in others) RoutineRow(r),
        ],
        if (store
            .list('exercises')
            .any((e) => e['owner_id'] == store.myId && e['archived'] != true)) ...[
          SectionTitle(
            'Tus ejercicios',
            aside: LinkButton(
              'Crear',
              Icons.videocam_outlined,
              () => push(context, const ExerciseForm()),
            ),
          ),
          SizedBox(
            height: 150 + MediaQuery.textScalerOf(context).scale(20),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final e in store.exercises.where(
                  (e) => e['owner_id'] == store.myId && e['scope'] != 'general',
                ))
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: SizedBox(
                      width: 168,
                      child: InkWell(
                        onTap: () => push(context, ExerciseScreen(e)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ExerciseMedia(e, ratio: 4 / 3),
                            const SizedBox(height: 6),
                            Text(
                              '${e['name']}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(top: 22),
            child: SurfaceCard(
              onTap: () => push(context, const ExerciseForm()),
              child: Row(
                children: [
                  Icon(Icons.videocam_outlined, size: 28, color: k.link),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Crea un ejercicio',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
                        ),
                        Text('Grábate o elige un video.', style: TextStyle(color: k.muted)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: k.muted),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
    child: Column(
      children: [
        Icon(icon, size: 28, color: context.skin.link),
        const SizedBox(height: 5),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
