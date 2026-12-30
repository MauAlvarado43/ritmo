import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import '../../ui/widgets/feedback.dart';

mixin FormErrors<T extends StatefulWidget> on State<T> {
  String? error;
  Future<void> go(Future<void> Function() work) async {
    setState(() => error = null);
    try {
      await work();
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) setState(() => error = errorText(e));
    }
  }

  Widget get problem => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Semantics(
            liveRegion: true,
            child: Text(error!, style: TextStyle(color: context.skin.danger)),
          ),
        );
}
