import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/surface_card.dart';

const _gears = [
  'Peso corporal',
  'Mancuerna',
  'Barra',
  'Máquina',
  'Polea',
  'Cintas de suspensión',
  'Kettlebell',
  'Banda elástica',
];
const _otherGear = 'Otro equipo';

/// The equipment of the filter: the handful of exercises with a towel, a bicycle or a sled go together.
String gearOf(Doc e) => _gears.contains(e['equipment']) ? '${e['equipment']}' : _otherGear;
const gears = [..._gears, _otherGear];

bool worksGroup(Doc e, String group) => (e['muscles'] as List).any((m) => muscles[m]?.$2 == group);

/// What the catalog opens with: where to look, and how many there are.
class CatalogGroups extends StatelessWidget {
  const CatalogGroups(this.exercises, {super.key, required this.onMuscle, required this.onGear});
  final List<Doc> exercises;
  final ValueChanged<String> onMuscle, onGear;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Por músculo', top: 14),
      _cards(context, groups, (e, g) => worksGroup(e, g), onMuscle),
      const SectionTitle('Por equipo'),
      _cards(context, gears, (e, g) => gearOf(e) == g, onGear),
    ],
  );

  Widget _cards(
    BuildContext context,
    List<String> names,
    bool Function(Doc, String) belongs,
    ValueChanged<String> onTap,
  ) {
    final count = {for (final n in names) n: exercises.where((e) => belongs(e, n)).length};
    final shown = names.where((n) => count[n]! > 0).toList();
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(44) + 24,
      ),
      itemCount: shown.length,
      itemBuilder: (_, i) => SurfaceCard(
        onTap: () => onTap(shown[i]),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(shown[i], style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            Text(
              plural(count[shown[i]]!, 'ejercicio', 'ejercicios'),
              maxLines: 1,
              style: TextStyle(fontSize: 14, color: context.skin.muted),
            ),
          ],
        ),
      ),
    );
  }
}
