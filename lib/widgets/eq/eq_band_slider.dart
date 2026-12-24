import 'package:flutter/material.dart';

import '../../core/theme/studio_theme.dart';

/// One vertical band: dB value (tap to reset), slider, frequency label.
class EqBandSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final String label;
  final ValueChanged<double> onChanged;
  final VoidCallback onReset;

  const EqBandSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.onChanged,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final r = value.round();
    final text = r > 0 ? '+$r' : '$r';
    return Column(
      children: [
        GestureDetector(
          onTap: onReset,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: r == 0 ? Colors.white54 : kStudioGold,
              ),
            ),
          ),
        ),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: Slider(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}
