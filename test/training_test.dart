import 'package:fitness_local_first/core/format.dart';
import 'package:fitness_local_first/domain/body_metrics.dart';
import 'package:fitness_local_first/domain/doc.dart';
import 'package:fitness_local_first/domain/plates.dart';
import 'package:fitness_local_first/domain/strength.dart';
import 'package:fitness_local_first/ui/theme/skin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plates on each side of the bar', () {
    expect(perSide(45), isEmpty);
    expect(perSide(135), [45]);
    expect(perSide(190), [45, 25, 2.5]);
    expect(perSide(92), [10, 10, 2.5]);
    expect(platesText(40), 'Menos que la barra sola');
  });
  test('estimates', () {
    expect(oneRep(100, 1), 100);
    expect(oneRep(90, 10), closeTo(120, .1));
    expect(oneRep(90, 30), oneRep(90, 12));
    expect(bmi(77.4, 175), closeTo(25.3, .05));
    expect(bodyFat('m', 175, 86, 38.5, null), closeTo(17.3, .6));
    expect(bodyFat('f', 165, 75, 32, null), isNull);
    expect(bodyFat('f', 165, 75, 32, 98), closeTo(28, 3));
    expect(bodyFat('m', 175, 30, 38, null), isNull);
    expect(restingKcal('m', 80, 180, 30), closeTo(1780, .1));
    expect(age(DateTime(2000, 12, 25), DateTime(2026, 12, 24)), 25);
  });
  test('strength keeps the best set of each day', () {
    Doc set(String day, num lb, int reps) => {
      'exercise_id': 'a',
      'exercise_name': 'Press',
      'weight_lb': lb,
      'reps': reps,
      'done_at': '${day}T18:00:00Z',
    };
    final l = strength([
      set('2026-12-01', 80, 10),
      set('2026-12-01', 90, 1),
      set('2026-12-08', 100, 10),
    ]).single;
    expect(l.points.map((p) => p.$2.round()), [107, 133]);
    expect(strength([set('2026-12-01', 80, 10)]), isEmpty);
  });
  test('days do not move with the time zone or the clock changes', () {
    expect(iso(parseDay('2026-12-24')), '2026-12-24');
    expect(iso(addDays(DateTime(2026, 12, 31), 1)), '2027-01-01');
    expect(iso(monday(DateTime(2026, 12, 24))), '2026-12-21');
    expect(daysBetween(DateTime(2026, 3, 7, 23), DateTime(2026, 3, 9, 1)), 2);
  });
  test('texts', () {
    expect(trim(92.5), '92.5');
    expect(trim(90.0), '90');
    expect(readNumber('77,4'), 77.4);
    expect(number(12345), '12,345');
    expect(number(-1.2, 1), '−1.2');
    expect(stopwatch(3729), '1:02:09');
    expect(duration(27000), '7 h 30 min');
    expect(plain('Sentadilla búlgara ÑU'), 'sentadilla bulgara nu');
    expect(
      goalText({'sets': 4, 'reps': 8, 'reps_max': 10, 'weight_lb': 92.5}),
      '4 × 8 a 10, 92.5 lb',
    );
    expect(goalText({'sets': 3, 'reps': null, 'seconds': 45}), '3 × 45 s');
  });
  test('any color a gym picks can be read, in light and dark', () {
    for (var r = 0; r < 256; r += 51) {
      for (var g = 0; g < 256; g += 51) {
        for (var b = 0; b < 256; b += 51) {
          for (final dark in [false, true]) {
            final s = Skin.of(Color.fromARGB(255, r, g, b), dark: dark);
            expect(Skin.contrast(s.onBrand, s.brand), greaterThanOrEqualTo(4.5));
            expect(Skin.contrast(s.link, s.bg), greaterThanOrEqualTo(4.5));
            expect(Skin.contrast(s.accent, s.bg), greaterThanOrEqualTo(3));
          }
        }
      }
    }
  });
}
