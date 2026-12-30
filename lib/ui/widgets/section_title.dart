import 'package:flutter/material.dart';

import '../theme/num_style.dart';
import '../theme/skin.dart';

// ---------------------------------------------------------------- pieces

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.aside, this.top = 26});
  final String text;
  final Widget? aside;
  final double top;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: numStyle(21, color: context.skin.ink)),
          ),
        ),
        ?aside,
      ],
    ),
  );
}
