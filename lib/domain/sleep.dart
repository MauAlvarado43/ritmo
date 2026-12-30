import '../core/format.dart';
import 'doc.dart';

// ---- sleep
int slept(List stages) =>
    stages.fold(0, (a, s) => a + (s[0] == 'awake' ? 0 : (s[1] as num).toInt()));

int sleptIn(Doc night) => slept(night['stages'] as List? ?? []) > 0
    ? slept(night['stages'])
    : at(night['ended_at']).difference(at(night['started_at'])).inMinutes;
