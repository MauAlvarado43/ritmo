import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../data/live.dart';
import '../../data/store/store.dart';
import '../../domain/doc.dart';
import '../../domain/muscles.dart';
import '../../domain/video_cut.dart';
import '../../ui/body/body_map.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/check_row.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/labeled_field.dart';
import '../../ui/widgets/screen.dart';
import '../../ui/widgets/segmented_control.dart';
import 'exercise_video_field.dart';

/// Creates or changes an exercise: record it or choose a video, trim it, and touch the muscles it works.
class ExerciseForm extends StatefulWidget {
  const ExerciseForm({super.key, this.of});
  final Doc? of;
  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm> {
  late final _name = TextEditingController(text: widget.of?['name']),
      _about = TextEditingController(text: widget.of?['description']),
      _gear = TextEditingController(text: widget.of?['equipment']);
  late final List<String> _main = [...?(widget.of?['muscles'] as List?)?.cast<String>()],
      _helps = [...?(widget.of?['secondary'] as List?)?.cast<String>()];
  late String _tracking = widget.of?['tracking'] ?? 'weight';
  late bool _share = widget.of?['shared_with_coach'] ?? false;
  VideoCut? _clip;
  String? _error;

  /// One tap: it does the work. Two: it helps. Three: out.
  void _touch(String muscle) => setState(() {
    _error = null;
    if (_main.remove(muscle)) {
      _helps.add(muscle);
    } else if (!_helps.remove(muscle)) {
      _main.add(muscle);
    }
  });

  String? get _missing => _name.text.trim().length < 2
      ? 'Ponle nombre al ejercicio.'
      : _main.isEmpty
      ? 'Toca en el cuerpo el músculo que más trabaja.'
      : null;

  Future<void> _save() async {
    if (_missing case final missing?) return setState(() => _error = missing);
    final id = widget.of?['id'] ?? newId();
    await store.saveExercise({
      'id': id,
      'name': _name.text.trim(),
      'description': _about.text.trim(),
      'steps': widget.of?['steps'] ?? [],
      'muscles': _main,
      'secondary': _helps,
      'equipment': _gear.text.trim(),
      'level': widget.of?['level'] ?? 0,
      'tracking': _tracking,
      'shared_with_coach': _share,
      'scope': widget.of?['scope'] ?? (store.asCoach ? 'coach' : 'personal'),
    }, clip: _clip);
    if (!mounted) return;
    toast(context, widget.of == null ? 'Ejercicio creado' : 'Ejercicio actualizado');
    Navigator.pop(context, store.get('exercises', id));
  }

  @override
  Widget build(BuildContext context) => Screen(
    title: widget.of == null ? 'Crear ejercicio' : 'Editar ejercicio',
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
        AppButton('Guardar ejercicio', Icons.save_outlined, _save),
      ],
    ),
    children: [
      ExerciseVideoField(of: widget.of, clip: _clip, onChanged: (v) => setState(() => _clip = v)),
      const SizedBox(height: 20),
      LabeledField(
        'Nombre',
        child: TextField(
          key: const Key('exercise-name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => _error == null ? null : setState(() => _error = null),
        ),
      ),
      LabeledField(
        'Músculos',
        hint: 'Toca una vez el principal y dos veces los que ayudan.',
        child: _MusclePicker(_main, _helps, onTouch: _touch),
      ),
      LabeledField(
        'Se registra con',
        child: SegmentedControl(
          value: _tracking,
          options: const [('weight', 'Peso y reps'), ('reps', 'Solo reps'), ('time', 'Tiempo')],
          onChanged: (v) => setState(() => _tracking = v),
        ),
      ),
      LabeledField(
        'Equipo',
        child: TextField(
          controller: _gear,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Barra, mancuerna, liga'),
        ),
      ),
      LabeledField(
        'Indicaciones',
        child: TextField(
          controller: _about,
          maxLines: 4,
          maxLength: 1500,
          textCapitalization: TextCapitalization.sentences,
        ),
      ),
      if (!Config.local && !store.asCoach)
        CheckRow(
          on: _share,
          label: 'Compartir con mi coach',
          onChanged: (v) => setState(() => _share = v),
        ),
    ],
  );
}

/// The body, to touch what the exercise works.
class _MusclePicker extends LiveWidget {
  const _MusclePicker(this.main, this.helps, {required this.onTouch});
  final List<String> main, helps;
  final ValueChanged<String> onTouch;

  String get _chosen => main.isEmpty
      ? 'Ninguno elegido'
      : [
          muscleNames(main),
          if (helps.isNotEmpty) 'ayudan: ${muscleNames(helps).toLowerCase()}',
        ].join('; ');

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 6),
      BodyPair(
        {for (final m in helps) m: 1, for (final m in main) m: 3},
        onPick: onTouch,
        sex: store.user['sex'] ?? 'm',
        width: 300,
      ),
      const SizedBox(height: 8),
      Text(
        _chosen,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ],
  );
}
