import 'package:flutter_test/flutter_test.dart';

import 'package:fitness_local_first/domain/failures.dart';
import 'package:fitness_local_first/domain/weights.dart';

void main() {
  test('exact kg conversion with comma/dot and no binary float rounding', () {
    expect(parseWeightGrams('22,5'), 22500);
    expect(parseWeightGrams(' 22.005 '), 22005);
    expect(parseWeightGrams('0'), 0);
    expect(parseWeightGrams('2000'), 2000000);
    expect(formatKg(22005), '22,005');
    expect(formatKg(22500), '22,5');
    expect(formatKg(0), '0');
    for (final invalid in [
      '',
      '-1',
      'NaN',
      'Infinity',
      '1e2',
      '1.0001',
      '2000.001',
      '2,3.4',
    ]) {
      expect(() => parseWeightGrams(invalid), throwsA(isA<AppFailure>()));
    }
  });
}
