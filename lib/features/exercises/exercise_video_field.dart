import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../domain/doc.dart';
import '../../domain/video_cut.dart';
import '../../ui/media/exercise_media.dart';
import '../../ui/media/looping_clip.dart';
import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';
import '../../ui/widgets/link_button.dart';
import '../../ui/widgets/navigation.dart';
import '../../ui/widgets/surface_card.dart';
import 'recorder_screen.dart';

/// The video of an exercise: record it or choose it, and keep the part that matters.
class ExerciseVideoField extends StatefulWidget {
  const ExerciseVideoField({
    super.key,
    required this.of,
    required this.clip,
    required this.onChanged,
  });

  /// The exercise that is being changed, which may have a video.
  final Doc? of;
  final VideoCut? clip;
  final ValueChanged<VideoCut?> onChanged;
  @override
  State<ExerciseVideoField> createState() => _ExerciseVideoFieldState();
}

class _ExerciseVideoFieldState extends State<ExerciseVideoField> {
  static const _longest = 30.0, _shortest = 1.0;

  /// How long the whole video is.
  double _length = 0;

  Future<void> _take(String path) async {
    final video = VideoPlayerController.file(File(path));
    try {
      await video.initialize();
      _length = video.value.duration.inMilliseconds / 1000;
      if (_length < .5) throw const FormatException();
      widget.onChanged((path: path, start: 0, end: _length > _longest ? _longest : _length));
    } catch (_) {
      if (mounted) toast(context, 'No pudimos abrir ese video. Prueba con otro.', bad: true);
    } finally {
      await video.dispose();
    }
  }

  Future<void> _record() async {
    final path = await push<String>(context, const RecorderScreen());
    if (path != null) await _take(path);
  }

  Future<void> _choose() async {
    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file != null) await _take(file.path);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clip case final clip?) return _trim(clip);
    final old = widget.of, hasVideo = old?['video'] != null || old?['file'] != null;
    return Column(
      children: [
        if (hasVideo)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ExerciseMedia(old!, play: true),
          ),
        Row(
          children: [
            Expanded(
              child: _Source(Icons.videocam_outlined, hasVideo ? 'Grabar otro' : 'Grabar', _record),
            ),
            const SizedBox(width: 12),
            Expanded(child: _Source(Icons.video_library_outlined, 'Elegir video', _choose)),
          ],
        ),
      ],
    );
  }

  Widget _trim(VideoCut clip) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: ColoredBox(
            color: Colors.black,
            child: LoopingClip(
              clip.path,
              key: ValueKey(clip.path),
              file: true,
              start: clip.start,
              end: clip.end,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
      RangeSlider(
        values: RangeValues(clip.start, clip.end),
        max: _length,
        activeColor: context.skin.accent,
        inactiveColor: context.skin.line,
        labels: RangeLabels(clip.start.toStringAsFixed(1), clip.end.toStringAsFixed(1)),
        onChanged: (v) {
          final length = v.end - v.start;
          if (length < _shortest || length > _longest) return;
          widget.onChanged((path: clip.path, start: v.start, end: v.end));
        },
      ),
      Row(
        children: [
          Expanded(
            child: Text(
              '${(clip.end - clip.start).toStringAsFixed(1)} segundos',
              style: TextStyle(color: context.skin.muted),
            ),
          ),
          LinkButton('Cambiar video', Icons.replay, () => widget.onChanged(null)),
        ],
      ),
    ],
  );
}

class _Source extends StatelessWidget {
  const _Source(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
    child: Column(
      children: [
        Icon(icon, size: 34, color: context.skin.link),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}
