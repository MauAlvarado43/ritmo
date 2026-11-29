class HealthImportSummary {
  const HealthImportSummary(
    this.added,
    this.updated,
    this.unchanged,
    this.stale,
  );
  final int added, updated, unchanged, stale;
  Map<String, int> toJson() => {
    'added': added,
    'updated': updated,
    'unchanged': unchanged,
    'stale': stale,
  };
}
