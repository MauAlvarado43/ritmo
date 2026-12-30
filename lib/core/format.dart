import 'package:intl/intl.dart';

const dayNames = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];

const dayShort = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

const dayLetters = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime get today => dayOf(DateTime.now());

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

DateTime monday(DateTime d) => addDays(d, 1 - d.weekday);

String iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String s) => dayOf(DateTime.parse(s.substring(0, 10)));

/// An instant from the server, in this phone's time.
DateTime at(String s) => DateTime.parse(s).toLocal();

String stamp(DateTime d) => d.toUtc().toIso8601String();

int daysBetween(DateTime a, DateTime b) => (dayOf(b).difference(dayOf(a)).inHours / 24).round();

String shortDate(DateTime d) => DateFormat('d MMM', 'es').format(d).replaceAll('.', '');

String longDate(DateTime d) => DateFormat("d 'de' MMMM", 'es').format(d);

String longDateYear(DateTime d) => '${longDate(d)} de ${d.year}';

String fullDate(DateTime d) {
  final s = DateFormat("EEEE, d 'de' MMMM", 'es').format(d);
  return s[0].toUpperCase() + s.substring(1);
}

String monthName(DateTime d) {
  final s = DateFormat('MMMM yyyy', 'es').format(d);
  return s[0].toUpperCase() + s.substring(1);
}

String clock(DateTime d) => DateFormat('H:mm').format(d);

String number(num n, [int digits = 0]) {
  final f = NumberFormat('#,##0${digits > 0 ? '.${'#' * digits}' : ''}', 'en');
  final s = f.format(n);
  return s == '-0' ? '0' : s.replaceFirst('-', '−');
}

String signed(double v) =>
    v.abs() < .05 ? '0' : '${v > 0 ? '+' : '−'}${trim(double.parse(v.abs().toStringAsFixed(1)))}';

String money(num n) => '\$${number(n, 2)}';

String plural(int n, String one, String many) => '${number(n)} ${n == 1 ? one : many}';

String ago(DateTime? d) {
  if (d == null) return 'Nunca';
  final n = daysBetween(d, DateTime.now());
  return n <= 0
      ? 'Hoy'
      : n == 1
      ? 'Ayer'
      : n < 31
      ? 'Hace $n días'
      : shortDate(d);
}

String duration(int seconds) {
  final m = (seconds / 60).round();
  return m < 60 ? '$m min' : '${m ~/ 60} h ${m % 60} min';
}

/// A stopwatch: 4:05, 1:02:09.
String stopwatch(int s) {
  final h = s ~/ 3600, m = (s % 3600) ~/ 60, x = (s % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$x' : '$m:$x';
}

String plain(String s) {
  const from = 'áéíóúüñÁÉÍÓÚÜÑ', to = 'aeiouunaeiouun';
  final b = StringBuffer();
  for (final c in s.split('')) {
    final i = from.indexOf(c);
    b.write(i < 0 ? c.toLowerCase() : to[i]);
  }
  return b.toString();
}

String initials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .take(2)
    .map((p) => p.isEmpty ? '' : p[0])
    .join()
    .toUpperCase();

/// The whole number or one decimal: 90, 92.5.
String trim(num? n) => n == null
    ? ''
    : n == n.roundToDouble()
    ? n.round().toString()
    : n.toStringAsFixed(1);

num? readNumber(String s) => num.tryParse(s.trim().replaceAll(',', '.'));
