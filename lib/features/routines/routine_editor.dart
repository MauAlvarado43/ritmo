import 'package:flutter/material.dart';

import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../ui/theme/num_style.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/section_title.dart';
import '../../ui/widgets/unsaved_guard.dart';
import '../exercises/catalog_screen.dart';
import 'routine_item.dart';
import 'routine_item_row.dart';
import 'routine_item_sheet.dart';
import 'week_day_picker.dart';

/// Writes a routine: one's own, or for a coach a template or someone's copy (`onSave`).
class RoutineEditor extends StatefulWidget {
  const RoutineEditor({super.key, this.of, this.start, this.onSave, this.title});
  final Doc? of;

  /// An exercise to begin with.
  final Doc? start;
  final Future<void> Function(Doc routine)? onSave;
  final String? title;
  @override
  State<RoutineEditor> createState() => _RoutineEditorState();
}

class _RoutineEditorState extends State<RoutineEditor> {
  late final _name = TextEditingController(text: widget.of?['name']),
      _notes = TextEditingController(text: widget.of?['notes']);
  late final List<int> _days = [...?(widget.of?['days'] as List?)?.cast<int>()];
  late final List<Doc> _items = [
    for (final i in widget.of?['items'] as List? ?? []) Doc.from(i),
    if (widget.start != null) itemFor(widget.start!),
  ];
  String? _error;
  bool _dirty = false;

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) return setState(() => _error = 'Ponle nombre a tu rutina');
    final routine = {
      ...?widget.of,
      'name': _name.text.trim(),
      'notes': _notes.text.trim(),
      'days': _days..sort(),
      'items': _items,
    };
    final save =
        widget.onSave ?? (r) => store.saveRoutine({...r, 'id': widget.of?['id'] ?? newId()});
    if (!await attempt(context, () => save(routine), done: 'Rutina guardada') || !mounted) return;
    setState(() => _dirty = false);
    Navigator.of(context).pop(true);
  }

  Future<void> _edit(int n) async {
    final item = await editRoutineItem(context, _items[n]);
    if (mounted) _change(() => item == null ? _items.removeAt(n) : _items[n] = item);
  }

  Future<void> _add() async {
    final exercise = await push<Doc>(context, const CatalogScreen(pick: true));
    if (exercise != null) _change(() => _items.add(itemFor(exercise)));
  }

  @override
  Widget build(BuildContext context) => UnsavedGuard(
    dirty: _dirty,
    text: 'Los cambios de esta rutina se pierden.',
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Volver',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      bottomNavigationBar: BottomBar(
        child: AppButton('Guardar rutina', Icons.save_outlined, _save),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(child: _head()),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverReorderableList(
              itemCount: _items.length,
              onReorderItem: (from, to) => _change(() => _items.insert(to, _items.removeAt(from))),
              itemBuilder: (_, n) => RoutineItemRow(
                _items[n],
                key: ObjectKey(_items[n]),
                index: n,
                onTap: () => _edit(n),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            sliver: SliverToBoxAdapter(child: _foot()),
          ),
        ],
      ),
    ),
  );

  Widget _head() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        widget.title ?? (widget.of == null ? 'Nueva rutina' : 'Editar rutina'),
        style: numStyle(32, color: context.skin.ink),
      ),
      const SizedBox(height: 16),
      LabeledField(
        'Nombre',
        child: TextField(
          key: const Key('routine-name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 100,
          onChanged: (_) => _change(() => _error = null),
          decoration: InputDecoration(errorText: _error, counterText: ''),
        ),
      ),
      LabeledField(
        'Días',
        child: WeekDayPicker(
          _days,
          onTap: (d) => _change(() => _days.contains(d) ? _days.remove(d) : _days.add(d)),
        ),
      ),
      Row(
        children: [
          const Expanded(child: SectionTitle('Ejercicios', top: 4)),
          if (_items.length > 1)
            Text('Mantén para mover', style: TextStyle(fontSize: 14, color: context.skin.muted)),
        ],
      ),
    ],
  );

  Widget _foot() => Column(
    children: [
      AppButton('Agregar ejercicio', Icons.add, _add, look: ButtonLook.plain),
      const SizedBox(height: 22),
      LabeledField(
        'Notas',
        child: TextField(
          controller: _notes,
          maxLines: 3,
          maxLength: 1000,
          onChanged: (_) => _dirty ? null : _change(() {}),
        ),
      ),
    ],
  );
}
