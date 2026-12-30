import 'package:flutter/material.dart';

import '../../core/clips.dart';
import '../../domain/doc.dart';
import '../body/body_map.dart';
import '../theme/skin.dart';
import '../widgets/cached_image.dart';
import 'drawing.dart';
import 'looping_clip.dart';

/// The color that the animations of assets/clips have behind, as a phone shows it.
const _clipBackground = Color(0xFFECEBEA);

/// What an exercise looks like. The first there is of: its video, the animation that comes with the app, its drawing or
/// the muscles it works. An app that comes with animations uses neither of the last two, so that all its images look
/// alike: there, what has none only gets an icon, and [has] tells where to leave it out.
///
/// Videos are kept on the phone the first time, so they also play at a gym without signal.
class ExerciseMedia extends StatelessWidget {
  const ExerciseMedia(
    this.exercise, {
    super.key,
    this.play = false,
    this.radius = 8,
    this.ratio = 16 / 9,
  });
  static bool has(Doc e) =>
      clips.isEmpty ||
      (e['file'] ?? e['video'] ?? e['poster']) != null ||
      clips.contains(e['slug']);

  final Doc exercise;
  final bool play;
  final double radius, ratio;

  bool get _own => exercise['scope'] != 'general';
  String? get _poster => exercise['poster'];
  Object? get _source => exercise['file'] ?? exercise['video'];
  String? get _clip =>
      _source == null && clips.contains(exercise['slug']) ? exercise['slug'] : null;
  Object? get _drawing => clips.isEmpty ? exercise['drawing'] : null;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    // Behind what is drawn for it, always light.
    final light = _drawing != null || (_poster != null && !_own);
    return Semantics(
      image: true,
      label: '${exercise['name']}',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: AspectRatio(
            aspectRatio: ratio,
            child: ColoredBox(
              color: _clip != null
                  ? _clipBackground
                  : light
                  ? Skin.video
                  : skin.surface,
              child: Stack(
                fit: StackFit.expand,
                children: _clip != null ? _animation(_clip!) : [_still(), ..._video()],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Square, on the same color as the background, so it is shown whole.
  List<Widget> _animation(String clip) => [
    Image.asset('assets/clips/$clip.webp', gaplessPlayback: true),
    if (play)
      LoopingClip('assets/clips/$clip.mp4', key: ValueKey(clip), asset: true, fit: BoxFit.contain),
  ];

  Widget _still() {
    final drawing = _drawing, muscles = exercise['muscles'] as List? ?? const [];
    if (drawing != null) return Drawing('$drawing', moving: play && _source == null);
    if (clips.isNotEmpty) {
      return Builder(
        builder: (context) => FractionallySizedBox(
          heightFactor: .4,
          child: FittedBox(child: Icon(Icons.fitness_center, color: context.skin.muted)),
        ),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: BodyMap(
          levelsOf(exercise),
          side: muscles.isNotEmpty && backMuscles.contains(muscles.first) ? 1 : 0,
        ),
      ),
    );
  }

  List<Widget> _video() {
    final source = _source, local = exercise['file'] != null;
    final fit = _own ? BoxFit.contain : BoxFit.cover;
    double? moment(String key) => local ? (exercise[key] as num?)?.toDouble() : null;
    return [
      if (_poster != null) CachedImage(_poster!, fit: fit),
      if (play && source != null)
        LoopingClip(
          '$source',
          key: ValueKey('$source'.split('?').first),
          file: local,
          start: moment('start') ?? 0,
          end: moment('end'),
          fit: fit,
        ),
    ];
  }
}
