import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/sleep.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/nav_card.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../health/sleep_screen.dart';
import '../health/steps_screen.dart';
import '../water/water_screen.dart';
import 'body_summary.dart';
import 'composition_cards.dart';
import 'main_measures.dart';
import 'measure_form.dart';
import 'measurements_section.dart';
import 'photos/photos_screen.dart';
import 'weight_section.dart';

class BodyTab extends LiveWidget {
  const BodyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final body = BodySummary(), night = store.nights.firstOrNull, steps = store.stepsOn(today);
    return Screen(
      title: 'Cuerpo',
      actions: [LinkButton('Medirme', Icons.straighten, () => push(context, const MeasureForm()))],
      children: [
        const MainMeasures(),
        const SizedBox(height: 12),
        WeightSection(body),
        if (body.index case final index?) BmiCard(index),
        CompositionCard(body),
        const MeasurementsSection(),
        const SectionTitle('Cada día'),
        DetailRow(
          'Sueño',
          night == null ? 'Sin datos' : duration(sleptIn(night) * 60),
          onTap: () => push(context, const SleepScreen()),
        ),
        DetailRow(
          'Pasos',
          steps == null ? 'Sin datos' : number(steps),
          onTap: () => push(context, const StepsScreen()),
        ),
        DetailRow(
          'Agua',
          '${trim(store.waterOn(today) / 1000)} L',
          onTap: () => push(context, const WaterScreen()),
        ),
        const SizedBox(height: 22),
        NavCard(
          Icons.photo_camera_outlined,
          'Fotos de progreso',
          'Solo tú las ves',
          onTap: () => push(context, const PhotosScreen()),
        ),
      ],
    );
  }
}
