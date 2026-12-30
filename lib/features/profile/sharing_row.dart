import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import '../../ui/widgets/check_row.dart';
import '../../ui/widgets/rows.dart';

class SharingRow extends StatelessWidget {
  const SharingRow(this.name, this.on, this.toggle, {super.key});
  final String name;
  final Map<String, bool> on;
  final ValueChanged<String>? toggle;
  @override
  Widget build(BuildContext context) => ListRow(
    pad: 2,
    child: Row(
      children: [
        Expanded(child: Text(name)),
        for (final (a, w, n) in const [('coach', 70.0, 'mi coach'), ('gym', 78.0, 'mi gimnasio')])
          SizedBox(
            width: w,
            child: Semantics(
              checked: on[a] ?? true,
              enabled: toggle != null,
              label: '$name para $n',
              child: InkWell(
                onTap: toggle == null ? null : () => toggle!(a),
                child: SizedBox(
                  height: 46,
                  child: Center(
                    child: toggle == null
                        ? Icon(Icons.check, color: context.skin.muted)
                        : CheckMark(on[a]!),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
