import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/body_metrics.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/sheets.dart';
import '../../ui/widgets/surface_card.dart';
import 'measure_form.dart';
import 'measurement_screen.dart';

/// Height, weight and waist, the three that everything else is worked out from. Touching one opens its history, or
/// writes it down if it is missing.
class MainMeasures extends LiveWidget {
  const MainMeasures({super.key});

  static Future<void> _askHeight(BuildContext context) async {
    final cm = await askNumber(context, 'estatura', store.user['height_cm'] ?? 170, unit: 'cm');
    if (cm == null) return;
    if (cm >= minHeight && cm <= maxHeight) return store.saveProfile({'height_cm': cm});
    if (context.mounted) {
      toast(context, 'Escribe un número entre $minHeight y $maxHeight.', bad: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    void open(String part) =>
        push(context, store.latest(part) == null ? const MeasureForm() : MeasurementScreen(part));
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          _Measure('Estatura', store.user['height_cm'], 'cm', () => _askHeight(context)),
          _Measure('Peso', store.latest('weight_kg'), 'kg', () => open('weight_kg')),
          _Measure('Cintura', store.latest('waist'), 'cm', () => open('waist')),
        ],
      ),
    );
  }
}

class _Measure extends StatelessWidget {
  const _Measure(this.name, this.value, this.unit, this.onTap);
  final String name, unit;
  final num? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(fontSize: 14, color: skin.muted)),
              const SizedBox(height: 2),
              FittedBox(
                child: Text.rich(
                  TextSpan(
                    children: value == null
                        ? [
                            TextSpan(
                              text: 'Anotar',
                              style: numStyle(24, color: skin.link),
                            ),
                          ]
                        : [
                            TextSpan(
                              text: trim(value),
                              style: numStyle(28, color: skin.ink),
                            ),
                            TextSpan(
                              text: ' $unit',
                              style: TextStyle(color: skin.muted),
                            ),
                          ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
