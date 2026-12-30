import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import 'exercise_screen.dart';

String? exerciseOrigin(Doc e) => e['scope'] == 'general' || e['scope'] == null
    ? null
    : e['owner_id'] == store.myId
    ? 'Tuyo'
    : e['scope'] == 'gym'
    ? 'De ${store.gym?['name'] ?? 'tu gimnasio'}'
    : 'De ${'${e['owner'] ?? 'tu coach'}'.split(' ').first}';

SliverGridDelegate exerciseGridDelegate(BuildContext context) =>
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 16,
      mainAxisExtent:
          (MediaQuery.sizeOf(context).width - 54) / 2 * 3 / 4 +
          MediaQuery.textScalerOf(context).scale(88),
    );

String _summary(Doc e) => [
  muscleNames((e['muscles'] as List).take(1)),
  if ('${e['equipment']}'.isNotEmpty) '${e['equipment']}'.toLowerCase(),
].join(', ');

/// For the exercises without an image.
class ExerciseRow extends StatelessWidget {
  const ExerciseRow(this.e, {super.key, required this.onTap});
  final Doc e;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListRow(
    onTap: onTap,
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${e['name']}', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                [_summary(e), ?exerciseOrigin(e)].join(' · '),
                style: TextStyle(fontSize: 14, color: context.skin.muted),
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: context.skin.muted),
      ],
    ),
  );
}

class ExerciseTile extends StatelessWidget {
  const ExerciseTile(this.e, {super.key, required this.onTap});
  final Doc e;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final k = context.skin, o = exerciseOrigin(e);
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        onLongPress: () => push(context, ExerciseScreen(e)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExerciseMedia(e, ratio: 4 / 3),
            const SizedBox(height: 7),
            Text(
              '${e['name']}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, height: 1.2),
            ),
            Text(
              _summary(e),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: k.muted),
            ),
            if (o != null)
              Text(
                o,
                maxLines: 1,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.link),
              ),
          ],
        ),
      ),
    );
  }
}

class ExerciseGrid extends StatelessWidget {
  const ExerciseGrid(this.list, {super.key});
  final List<Doc> list;
  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: exerciseGridDelegate(context),
    itemCount: list.length,
    itemBuilder: (_, i) =>
        ExerciseTile(list[i], onTap: () => push(context, ExerciseScreen(list[i]))),
  );
}
