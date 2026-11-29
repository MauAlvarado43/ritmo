class HealthAccess {
  const HealthAccess({
    required this.available,
    this.needsUpdate = false,
    this.grantedKinds = const {},
    this.historyAvailable = false,
    this.historyGranted = false,
  });
  final bool available, needsUpdate, historyAvailable, historyGranted;
  final Set<String> grantedKinds;
  factory HealthAccess.fromMap(Map<Object?, Object?> m) => HealthAccess(
    available: m['available'] == true,
    needsUpdate: m['needsUpdate'] == true,
    grantedKinds: (m['grantedKinds'] as List? ?? []).cast<String>().toSet(),
    historyAvailable: m['historyAvailable'] == true,
    historyGranted: m['historyGranted'] == true,
  );
}

class HealthPage {
  const HealthPage(this.records, this.nextPageToken);
  final List<Map<String, dynamic>> records;
  final String? nextPageToken;
}

abstract class HealthSource {
  Future<HealthAccess> status();
  Future<HealthAccess> authorize(Set<String> kinds, {required bool history});
  Future<HealthPage> readPage(
    String kind,
    DateTime start,
    DateTime endExclusive,
    String? token,
  );
  Future<void> openSettings();
}
