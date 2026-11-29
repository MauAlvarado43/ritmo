import 'package:flutter/material.dart';

enum BadgeTone { series, repetitions, pounds, kilograms, pulse }

class DataBadge extends StatelessWidget {
  const DataBadge(this.text, {super.key, this.tone = BadgeTone.series});
  final String text;
  final BadgeTone tone;
  @override
  Widget build(BuildContext context) {
    final (bg, ink) = switch (tone) {
      BadgeTone.series => (const Color(0xFF382447), const Color(0xFFDBBCFF)),
      BadgeTone.repetitions => (
        const Color(0xFF203B33),
        const Color(0xFFABDEC9),
      ),
      BadgeTone.pounds => (const Color(0xFF403025), const Color(0xFFEDC29F)),
      BadgeTone.kilograms => (const Color(0xFF23374A), const Color(0xFFB6D6F4)),
      BadgeTone.pulse => (const Color(0xFF422739), const Color(0xFFEEAFC9)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
