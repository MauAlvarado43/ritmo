import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../theme/num_style.dart';
import '../theme/skin.dart';
import 'app_button.dart';

Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  bool tall = false,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (c) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(c).height * .92,
        minHeight: tall ? MediaQuery.sizeOf(c).height * .8 : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Text(title, style: numStyle(24, color: c.skin.ink)),
            ),
          Flexible(
            child: tall
                ? builder(c)
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        title == null ? 0 : 20,
                        0,
                        title == null ? 0 : 20,
                        MediaQuery.paddingOf(c).bottom + 12,
                      ),
                      child: builder(c),
                    ),
                  ),
          ),
        ],
      ),
    ),
  ),
);

/// Asks before something that cannot be taken back lightly. The button repeats what is going to happen.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  IconData icon = Icons.delete_outline,
}) async =>
    await showSheet<bool>(
      context,
      title: title,
      builder: (c) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: TextStyle(color: c.skin.muted)),
          const SizedBox(height: 20),
          AppButton(action, icon, () => Navigator.pop(c, true), look: ButtonLook.dangerFill),
          const SizedBox(height: 10),
          AppButton('Cancelar', Icons.close, () => Navigator.pop(c, false), look: ButtonLook.plain),
        ],
      ),
    ) ??
    false;

Future<num?> askNumber(
  BuildContext context,
  String title,
  num? value, {
  String? unit,
  String action = 'Listo',
}) {
  final c = TextEditingController(text: trim(value))
    ..selection = TextSelection(baseOffset: 0, extentOffset: trim(value).length);
  return showSheet<num>(
    context,
    title: title[0].toUpperCase() + title.substring(1),
    builder: (x) => Column(
      children: [
        TextField(
          controller: c,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
          style: numStyle(34, color: x.skin.ink),
          textAlign: TextAlign.center,
          decoration: InputDecoration(suffixText: unit),
          onSubmitted: (v) => Navigator.pop(x, readNumber(v)),
        ),
        const SizedBox(height: 14),
        AppButton(action, Icons.check, () => Navigator.pop(x, readNumber(c.text))),
      ],
    ),
  );
}
