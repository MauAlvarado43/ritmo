import 'dart:math';

// ---- body: estimates, and shown as such

const bodyParts = [
  ('weight_kg', 'Peso', 'kg'),
  ('neck', 'Cuello', 'cm'),
  ('shoulders', 'Hombros', 'cm'),
  ('chest', 'Pecho', 'cm'),
  ('arm', 'Brazo', 'cm'),
  ('waist', 'Cintura', 'cm'),
  ('hip', 'Cadera', 'cm'),
  ('thigh', 'Muslo', 'cm'),
  ('calf', 'Pantorrilla', 'cm'),
];

/// The ones that matter the most, with the height.
final mainParts = [
  for (final p in bodyParts)
    if (p.$1 == 'weight_kg' || p.$1 == 'waist') p,
];
final moreParts = [
  for (final p in bodyParts)
    if (!mainParts.contains(p)) p,
];

/// In centimeters.
const minHeight = 80, maxHeight = 250;

int age(DateTime born, [DateTime? on]) {
  final n = on ?? DateTime.now();
  return n.year -
      born.year -
      (n.month < born.month || (n.month == born.month && n.day < born.day) ? 1 : 0);
}

double? bmi(num? kg, num? cm) => kg == null || cm == null || cm <= 0 ? null : kg / pow(cm / 100, 2);

/// Body fat from tape measurements (US Navy); only when every measure it needs is there.
double? bodyFat(String? sex, num? cm, num? waist, num? neck, num? hip) {
  if (sex == null || cm == null || waist == null || neck == null || (sex == 'f' && hip == null)) {
    return null;
  }
  final girth = sex == 'm' ? waist - neck : waist + hip! - neck;
  if (girth <= 0) return null;
  double log10(num x) => log(x) / ln10;
  final v = sex == 'm'
      ? 495 / (1.0324 - .19077 * log10(girth) + .15456 * log10(cm)) - 450
      : 495 / (1.29579 - .35004 * log10(girth) + .221 * log10(cm)) - 450;
  return v > 2 && v < 65 ? v : null;
}

/// Calories at rest (Mifflin-St Jeor).
double? restingKcal(String? sex, num? kg, num? cm, int? years) =>
    sex == null || kg == null || cm == null || years == null
    ? null
    : 10 * kg + 6.25 * cm - 5 * years + (sex == 'm' ? 5 : -161);
