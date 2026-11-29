class TrainingGuide {
  const TrainingGuide({
    this.phase = 'pick',
    this.selectedId,
    this.repetitions = 10,
    this.milliLb = 0,
    this.restElapsedMs = 0,
    this.extra = false,
  });
  final String phase;
  final String? selectedId;
  final int repetitions, milliLb, restElapsedMs;
  final bool extra;
  Map<String, Object?> toJson() => {
    'version': 1,
    'phase': phase,
    'selectedId': selectedId,
    'repetitions': repetitions,
    'milliLb': milliLb,
    'restElapsedMs': restElapsedMs,
    'extra': extra,
  };
  factory TrainingGuide.fromJson(Map<String, dynamic> json) => TrainingGuide(
    phase: json['phase'] as String? ?? 'pick',
    selectedId: json['selectedId'] as String?,
    repetitions: json['repetitions'] as int? ?? 10,
    milliLb: json['milliLb'] as int? ?? 0,
    restElapsedMs: json['restElapsedMs'] as int? ?? 0,
    extra: json['extra'] == true,
  );
}
