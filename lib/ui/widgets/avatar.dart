import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../theme/skin.dart';
import 'cached_image.dart';

class Avatar extends StatelessWidget {
  const Avatar(this.who, {super.key, this.size = 40, this.color, this.on});
  final Map? who;
  final double size;
  final Color? color, on;
  @override
  Widget build(BuildContext context) {
    final letters = Center(
      child: Text(
        initials('${who?['name'] ?? '?'}'),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: size * .36,
          color: on ?? context.skin.ink,
        ),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? context.skin.surface),
        child: who?['photo'] == null ? letters : CachedImage('${who!['photo']}', fallback: letters),
      ),
    );
  }
}
