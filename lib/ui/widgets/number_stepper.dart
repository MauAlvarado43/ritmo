import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/format.dart';
import '../theme/num_style.dart';
import '../theme/skin.dart';
import 'sheets.dart';

/// Minus, the value and plus. Tapping the value lets you write it; holding a button keeps going.
class NumberStepper extends StatefulWidget {
  const NumberStepper({
    super.key,
    required this.value,
    required this.step,
    required this.unit,
    required this.onChanged,
    this.min = 0,
    this.max = 2000,
  });
  final num value, step, min, max;
  final String unit;
  final ValueChanged<num> onChanged;
  @override
  State<NumberStepper> createState() => _NumberStepperState();
}

class _NumberStepperState extends State<NumberStepper> {
  Timer? _hold;
  void _go(int d) {
    final v = (widget.value + d * widget.step).clamp(widget.min, widget.max);
    if (v == widget.value) return;
    HapticFeedback.selectionClick();
    widget.onChanged(v);
  }

  @override
  void dispose() {
    _hold?.cancel();
    super.dispose();
  }

  Future<void> _write() async {
    final v = await askNumber(context, widget.unit, widget.value);
    if (v != null) widget.onChanged(v.clamp(widget.min, widget.max));
  }

  Widget _btn(IconData i, String label, int d) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      onLongPressStart: (_) =>
          _hold = Timer.periodic(const Duration(milliseconds: 110), (_) => _go(d)),
      onLongPressEnd: (_) => _hold?.cancel(),
      onLongPressCancel: () => _hold?.cancel(),
      child: Material(
        color: context.skin.surface,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => _go(d),
          child: SizedBox(width: 48, height: 52, child: Icon(i, size: 24, color: context.skin.ink)),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _btn(Icons.remove, 'Menos ${widget.unit}', -1),
      Expanded(
        child: Semantics(
          button: true,
          label: 'Escribir ${widget.unit}',
          child: InkWell(
            onTap: _write,
            child: Column(
              children: [
                FittedBox(
                  child: Text(trim(widget.value), style: numStyle(36, color: context.skin.ink)),
                ),
                Text(
                  widget.unit,
                  style: TextStyle(fontSize: 14, color: context.skin.muted, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
      _btn(Icons.add, 'Más ${widget.unit}', 1),
    ],
  );
}
