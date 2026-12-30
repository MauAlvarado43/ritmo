import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/store/store.dart';
import '../../devices/devices.dart';
import '../../domain/body_metrics.dart';
import '../../domain/doc.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/more_menu.dart';
import '../../ui/widgets/rows.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/sheets.dart';

/// Writes down the measures of a day, or corrects them. Only what is filled in is saved.
class MeasureForm extends StatefulWidget {
  const MeasureForm({super.key, this.of});
  final Doc? of;
  @override
  State<MeasureForm> createState() => _MeasureFormState();
}

class _MeasureFormState extends State<MeasureForm> {
  late DateTime _day = widget.of == null ? today : parseDay(widget.of!['day']);
  late final _fields = {
    for (final (key, _, _) in bodyParts) key: TextEditingController(text: trim(widget.of?[key])),
  };

  /// It hardly changes, so it is kept with the person and not with each day.
  final _height = TextEditingController();
  late bool _more = moreParts.any((p) => (widget.of?[p.$1] ?? store.latest(p.$1)) != null);
  String? _error;

  /// Nothing if it is empty. Fails with what to correct.
  num? _read(TextEditingController field, String name, num low, num high) {
    if (field.text.trim().isEmpty) return null;
    final n = readNumber(field.text);
    if (n == null || n < low || n > high) {
      throw FormatException('Revisa ${name.toLowerCase()}: escribe un número entre $low y $high.');
    }
    return double.parse(n.toStringAsFixed(1));
  }

  Future<void> _save() async {
    final num? height;
    final values = <String, num>{};
    try {
      height = _read(_height, 'estatura', minHeight, maxHeight);
      for (final (key, name, _) in bodyParts) {
        final weight = key == 'weight_kg';
        final n = _read(_fields[key]!, name, weight ? 20 : 5, weight ? 400 : 300);
        if (n != null) values[key] = n;
      }
      if (values.isEmpty && height == null) {
        throw const FormatException('Escribe al menos una medida.');
      }
    } on FormatException catch (e) {
      return setState(() => _error = e.message);
    }
    if (height != null) await store.saveProfile({'height_cm': height});
    if (values.isNotEmpty) await _saveDay(values);
    if (!mounted) return;
    toast(context, 'Medidas guardadas');
    Navigator.pop(context);
  }

  /// What was already written that day stays, unless it is corrected now.
  Future<void> _saveDay(Map<String, num> values) {
    final same =
        widget.of ??
        store
            .list('measurements')
            .where((m) => m['day'] == iso(_day) && m['source'] != 'health')
            .firstOrNull;
    return store.put('measurements', same?['id'] ?? newId(), {
      if (widget.of == null) ...?same,
      'day': iso(_day),
      ...values,
      'source': 'manual',
    });
  }

  Future<void> _pickDay() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (day != null) setState(() => _day = day);
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: '¿Eliminar esta medición?',
      text: 'Se borran todas las medidas del ${longDate(_day)}.',
      action: 'Eliminar medición',
    );
    if (!sure || !mounted) return;
    Navigator.pop(context);
    await devices.forget('measurements', widget.of!['id']);
  }

  Widget _field((String, String, String) part) {
    final (key, name, unit) = part;
    return _MeasureField(
      name,
      unit,
      _fields[key]!,
      key: Key('m-$key'),
      last: widget.of == null ? store.latest(key) : null,
      onChanged: _clear,
    );
  }

  void _clear() => _error == null ? null : setState(() => _error = null);

  @override
  Widget build(BuildContext context) => Screen(
    title: widget.of == null ? 'Medirme' : 'Corregir medidas',
    actions: [
      if (widget.of != null)
        MoreMenu([MenuAction(Icons.delete_outline, 'Eliminar medición', _delete, danger: true)]),
    ],
    bottom: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Semantics(
              liveRegion: true,
              child: Text(_error!, style: TextStyle(color: context.skin.danger)),
            ),
          ),
        AppButton('Guardar medidas', Icons.save_outlined, _save),
      ],
    ),
    children: [
      DetailRow('Fecha', iso(_day) == iso(today) ? 'Hoy' : longDate(_day), onTap: _pickDay),
      const SizedBox(height: 16),
      if (widget.of == null)
        _MeasureField(
          'Estatura',
          'cm',
          _height,
          key: const Key('m-height_cm'),
          last: store.user['height_cm'],
          onChanged: _clear,
        ),
      for (final part in mainParts) _field(part),
      if (_more) ...[
        const SectionTitle('Más medidas', top: 10),
        for (final part in moreParts) _field(part),
        Text(
          'Mídete con la cinta pegada a la piel, sin apretar, y siempre a la misma hora.',
          style: TextStyle(color: context.skin.muted),
        ),
      ] else
        Align(
          alignment: Alignment.centerLeft,
          child: LinkButton('Más medidas', Icons.add, () => setState(() => _more = true)),
        ),
    ],
  );
}

class _MeasureField extends StatelessWidget {
  const _MeasureField(
    this.name,
    this.unit,
    this.controller, {
    super.key,
    required this.last,
    required this.onChanged,
  });
  final String name, unit;
  final TextEditingController controller;
  final num? last;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
              if (last != null)
                Text(
                  'Última: ${trim(last)} $unit',
                  style: TextStyle(fontSize: 14, color: context.skin.muted),
                ),
            ],
          ),
        ),
        SizedBox(
          width: 130,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.right,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(suffixText: unit),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    ),
  );
}
