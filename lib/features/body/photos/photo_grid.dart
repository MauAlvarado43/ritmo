import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../domain/doc.dart';
import '../../../ui/widgets/feedback.dart';
import '../../../ui/widgets/link_button.dart';
import '../../../ui/widgets/sheets.dart';
import 'progress_photos.dart';

/// All the photos, the newest first. Touching one shows it large.
class PhotoGrid extends StatelessWidget {
  const PhotoGrid(this.photos, {super.key});
  final List<Doc> photos;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    childAspectRatio: 3 / 4,
    children: [for (final photo in photos.reversed) _Thumbnail(photo)],
  );
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail(this.photo);
  final Doc photo;

  @override
  Widget build(BuildContext context) {
    final day = parseDay(photo['day']);
    return Semantics(
      button: true,
      label: 'Foto del ${longDate(day)}',
      child: InkWell(
        onTap: () => _open(context, photo),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProgressPhoto(photo),
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  child: Text(
                    shortDate(day),
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _open(BuildContext context, Doc photo) => showSheet<void>(
  context,
  builder: (sheet) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * .62),
            child: ProgressPhoto(photo),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Row(
          children: [
            Expanded(child: Text(longDate(parseDay(photo['day'])))),
            LinkButton('Eliminar', Icons.delete_outline, () {
              Navigator.pop(sheet);
              _remove(context, photo);
            }, danger: true),
          ],
        ),
      ),
    ],
  ),
);

Future<void> _remove(BuildContext context, Doc photo) async {
  final sure = await confirm(
    context,
    title: '¿Eliminar esta foto?',
    text: 'No se puede recuperar.',
    action: 'Eliminar foto',
  );
  if (sure && context.mounted) await attempt(context, () => ProgressPhotos.remove(photo));
}
