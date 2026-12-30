import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/api_error.dart';
import '../theme/skin.dart';

void toast(BuildContext context, String text, {bool bad = false}) =>
    _say(ScaffoldMessenger.of(context), context.skin, text, bad: bad);

void _say(ScaffoldMessengerState messenger, Skin s, String text, {bool bad = false}) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      backgroundColor: bad ? s.dangerFill : null,
      duration: Duration(milliseconds: bad ? 5000 : 2400),
      content: Row(
        children: [
          Icon(
            bad ? Icons.warning_amber_rounded : Icons.check,
            size: 20,
            color: bad ? Colors.white : s.bg,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: bad ? const TextStyle(color: Colors.white) : null),
          ),
        ],
      ),
    ),
  );

String errorText(Object e) => e is ApiError ? e.message : 'Algo salió mal. Inténtalo de nuevo.';

/// Runs something that may fail and says how it went.
Future<bool> attempt(BuildContext context, Future<void> Function() work, {String? done}) async {
  // Taken before: the work may take away the very widget that asked for it.
  final messenger = ScaffoldMessenger.of(context), skin = context.skin;
  try {
    await work();
    if (messenger.mounted && done != null) _say(messenger, skin, done);
    return true;
  } catch (e) {
    if (messenger.mounted) _say(messenger, skin, errorText(e), bad: true);
    return false;
  }
}
