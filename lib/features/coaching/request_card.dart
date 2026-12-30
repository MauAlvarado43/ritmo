import 'package:flutter/material.dart';

import '../../ui/theme/skin.dart';
import '../../ui/widgets/app_button.dart';
import '../../ui/widgets/avatar.dart';
import '../../ui/widgets/surface_card.dart';

/// Someone who asks to train together, and the two answers.
class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    required this.person,
    required this.title,
    required this.text,
    this.message = '',
    required this.onAnswer,
  });
  final Map person;
  final String title, text, message;
  final Future<void> Function({required bool accept}) onAnswer;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Avatar(person, size: 44, color: context.skin.bg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
                  Text(text, style: TextStyle(color: context.skin.muted)),
                ],
              ),
            ),
          ],
        ),
        if (message.isNotEmpty)
          Padding(padding: const EdgeInsets.only(top: 10), child: Text('«$message»')),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppButton(
                'Rechazar',
                Icons.close,
                () => onAnswer(accept: false),
                look: ButtonLook.plain,
                small: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton('Aceptar', Icons.check, () => onAnswer(accept: true), small: true),
            ),
          ],
        ),
      ],
    ),
  );
}
