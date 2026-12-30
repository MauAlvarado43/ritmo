import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';

/// Whose a routine is, in words. One's own says nothing.
String? originOf(Doc r) =>
    r['scope'] == 'personal' || (r['owner_id'] == store.myId && r['scope'] == 'coach')
    ? null
    : r['scope'] == 'gym'
    ? 'De ${store.gym?['name'] ?? 'tu gimnasio'}'
    : 'De ${r['owner'] ?? 'tu coach'}';

String daysText(List days) => days.isEmpty
    ? 'Sin días fijos'
    : days.length == 7
    ? 'Todos los días'
    : days.map((d) => dayShort[d]).join(', ');
