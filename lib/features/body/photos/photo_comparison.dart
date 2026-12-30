import 'package:flutter/material.dart';

import '../../../core/format.dart';
import '../../../domain/doc.dart';
import 'progress_photos.dart';

/// Two photos one over the other, with a line that is dragged to go from one to the other.
class PhotoComparison extends StatefulWidget {
  const PhotoComparison(this.before, this.after, {super.key});
  final Doc before, after;
  @override
  State<PhotoComparison> createState() => _PhotoComparisonState();
}

class _PhotoComparisonState extends State<PhotoComparison> {
  double _split = .5;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Text(shortDate(parseDay(widget.before['day']))),
          const Spacer(),
          Text(shortDate(parseDay(widget.after['day']))),
        ],
      ),
      const SizedBox(height: 6),
      LayoutBuilder(
        builder: (_, size) => GestureDetector(
          onHorizontalDragUpdate: (d) =>
              setState(() => _split = (d.localPosition.dx / size.maxWidth).clamp(.02, .98)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(aspectRatio: 3 / 4, child: _photos(size.maxWidth * _split)),
          ),
        ),
      ),
    ],
  );

  Widget _photos(double x) => Stack(
    fit: StackFit.expand,
    children: [
      ProgressPhoto(widget.after),
      ClipRect(clipper: _LeftClipper(_split), child: ProgressPhoto(widget.before)),
      Positioned(
        left: x - 1.5,
        top: 0,
        bottom: 0,
        child: Container(width: 3, color: Colors.white),
      ),
      Positioned(
        left: x - 20,
        top: 0,
        bottom: 0,
        child: const Center(
          child: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.swap_horiz, color: Colors.black),
          ),
        ),
      ),
    ],
  );
}

class _LeftClipper extends CustomClipper<Rect> {
  _LeftClipper(this.part);
  final double part;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width * part, size.height);
  @override
  bool shouldReclip(_LeftClipper old) => old.part != part;
}
