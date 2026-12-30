import '../core/format.dart';

const plates = [45.0, 35.0, 25.0, 10.0, 5.0, 2.5];

/// The plates that go on each side of a 45 lb bar.
List<double> perSide(num lb) {
  var rest = (lb - 45) / 2;
  final out = <double>[];
  for (final p in plates) {
    while (rest >= p - 1e-9) {
      out.add(p);
      rest -= p;
    }
  }
  return out;
}

String platesText(num lb) {
  final p = perSide(lb);
  return lb < 45
      ? 'Menos que la barra sola'
      : p.isEmpty
      ? 'Solo la barra'
      : 'Por lado: ${p.map(trim).join(' + ')}';
}
