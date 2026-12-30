import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_drawing/path_drawing.dart';

import '../../domain/muscles.dart';
import '../theme/skin.dart';

/// The shapes of the body, front and back, for a man and a woman.
class BodyShapes {
  static Map<String, List<Map<String, List<Path>>>>? _all;
  static const boxes = {
    'm': [Rect.fromLTWH(0, 0, 724, 1448), Rect.fromLTWH(724, 0, 724, 1448)],
    'f': [Rect.fromLTWH(-50, -40, 734, 1538), Rect.fromLTWH(756, 0, 774, 1448)],
  };
  static Future<void> load() async {
    if (_all != null) return;
    final Map raw = jsonDecode(await rootBundle.loadString('assets/data/body.json'));
    _all = raw.map(
      (sex, sides) => MapEntry('$sex', [
        for (final side in sides)
          {
            for (final MapEntry(:key, :value) in (side as Map).entries)
              '$key': [for (final d in value) parseSvgPathData('$d')],
          },
      ]),
    );
  }

  static Map<String, List<Path>> get(String sex, int side) => _all?[sex]?[side] ?? const {};
  static String muscle(String part) => part == 'obliques' ? 'abs' : part;
}

class BodyMap extends StatelessWidget {
  const BodyMap(this.level, {super.key, this.side = 0, this.sex = 'm', this.onPick, this.label});

  /// Each muscle from 1 (helps) to 3 (does the work).
  final Map<String, int> level;
  final int side;
  final String sex;
  final ValueChanged<String>? onPick;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final s = context.skin, box = BodyShapes.boxes[sex]![side], parts = BodyShapes.get(sex, side);
    return Semantics(
      image: true,
      label:
          label ??
          '${side == 0 ? 'Frente' : 'Espalda'} del cuerpo${level.isEmpty ? '' : ': ${muscleNames(level.keys)}'}',
      child: AspectRatio(
        aspectRatio: box.width / box.height,
        child: LayoutBuilder(
          builder: (_, c) {
            final k = c.maxWidth / box.width,
                paint = CustomPaint(
                  size: c.biggest,
                  painter: _BodyPainter(parts, box, k, level, s),
                );
            if (onPick == null) return paint;
            return GestureDetector(
              onTapUp: (d) {
                final at = d.localPosition / k + box.topLeft;
                // The nearest muscle within a finger's width: some of them are thin.
                String? best;
                var far = 60.0;
                parts.forEach((part, paths) {
                  final m = BodyShapes.muscle(part);
                  if (!muscles.containsKey(m)) return;
                  for (final p in paths) {
                    final dist = p.contains(at) ? 0.0 : (p.getBounds().center - at).distance;
                    if (dist < far) {
                      far = dist;
                      best = m;
                    }
                  }
                });
                if (best != null) {
                  HapticFeedback.selectionClick();
                  onPick!(best!);
                }
              },
              child: paint,
            );
          },
        ),
      ),
    );
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(this.parts, this.box, this.k, this.level, this.s);
  final Map<String, List<Path>> parts;
  final Rect box;
  final double k;
  final Map<String, int> level;
  final Skin s;
  static const _strength = [0.0, .34, .66, 1.0];
  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(k)
      ..translate(-box.left, -box.top);
    parts.forEach((part, paths) {
      final n = level[BodyShapes.muscle(part)] ?? 0,
          paint = Paint()..color = s.mix(_strength[n.clamp(0, 3)]);
      for (final p in paths) {
        canvas.drawPath(p, paint);
      }
    });
  }

  @override
  bool shouldRepaint(_BodyPainter o) =>
      o.level != level || o.s != s || o.k != k || o.parts != parts;
}

class BodyPair extends StatelessWidget {
  const BodyPair(this.level, {super.key, this.sex = 'm', this.onPick, this.width = 240});
  final Map<String, int> level;
  final String sex;
  final ValueChanged<String>? onPick;
  final double width;
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(
            child: BodyMap(level, sex: sex, onPick: onPick),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: BodyMap(level, side: 1, sex: sex, onPick: onPick),
          ),
        ],
      ),
    ),
  );
}

Map<String, int> levelsOf(Map e) => {
  for (final m in e['secondary'] ?? []) '$m': 1,
  for (final m in e['muscles'] ?? []) '$m': 3,
};

const backMuscles = {
  'upper-back',
  'lower-back',
  'trapezius',
  'hamstring',
  'gluteal',
  'triceps',
  'calves',
};
