/// Numeric BMI only. Height is the user's stored profile height, not inferred.
double? bodyMassIndex(int? weightGrams, int? heightMm) {
  if (weightGrams == null ||
      weightGrams <= 0 ||
      heightMm == null ||
      heightMm <= 0) {
    return null;
  }
  return weightGrams * 1000 / (heightMm * heightMm);
}
