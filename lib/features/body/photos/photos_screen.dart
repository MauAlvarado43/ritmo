import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/live.dart';
import '../../../ui/theme/skin.dart';
import '../../../ui/widgets/app_button.dart';
import '../../../ui/widgets/empty_state.dart';
import '../../../ui/widgets/screen.dart';
import '../../../ui/widgets/section_title.dart';
import '../../../ui/widgets/segmented_control.dart';
import 'photo_comparison.dart';
import 'photo_grid.dart';
import 'progress_photos.dart';

/// Progress photos and a way to compare two of them.
class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key});
  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> with LiveState {
  String _pose = 'front';

  @override
  void initState() {
    super.initState();
    ProgressPhotos.sync();
  }

  Future<void> _add(ImageSource from) async {
    final photo = await ImagePicker().pickImage(
      source: from,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 88,
    );
    if (photo != null) await ProgressPhotos.add(_pose, photo.path);
  }

  @override
  Widget build(BuildContext context) {
    final photos = ProgressPhotos.of(_pose);
    return Screen(
      title: 'Fotos de progreso',
      bottom: Row(
        children: [
          Expanded(
            child: AppButton(
              'De la galería',
              Icons.photo_library_outlined,
              () => _add(ImageSource.gallery),
              look: ButtonLook.plain,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              'Tomar foto',
              Icons.photo_camera_outlined,
              () => _add(ImageSource.camera),
            ),
          ),
        ],
      ),
      children: [
        SegmentedControl(
          value: _pose,
          options: [for (final pose in poses.entries) (pose.key, pose.value)],
          onChanged: (v) => setState(() => _pose = v),
        ),
        const SizedBox(height: 16),
        if (photos.isEmpty)
          const EmptyState(
            Icons.photo_camera_outlined,
            'Toma la primera',
            text: 'Misma luz, misma distancia y misma pose: así se nota el cambio.',
          ),
        if (photos.length > 1) ...[
          PhotoComparison(photos.first, photos.last),
          const SectionTitle('Todas'),
        ],
        PhotoGrid(photos),
        if (ProgressPhotos.waiting)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'Las nuevas se guardan en tu cuenta cuando haya internet.',
              style: TextStyle(color: context.skin.muted),
            ),
          ),
      ],
    );
  }
}
