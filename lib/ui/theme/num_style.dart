import 'package:flutter/material.dart';

TextStyle numStyle(double size, {Color? color, FontWeight weight = FontWeight.w700}) => TextStyle(
  fontFamily: 'BarlowCond',
  fontSize: size,
  fontWeight: weight,
  height: 1.05,
  letterSpacing: -.01 * size,
  color: color,
  fontFeatures: const [FontFeature.tabularFigures()],
);
