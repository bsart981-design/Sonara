import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Picks a representative, fairly vivid color from raw RGBA pixels.
Color? dominantColorFromRgba(Uint8List rgba) {
  var r = 0.0;
  var g = 0.0;
  var b = 0.0;
  var total = 0.0;
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final pr = rgba[i] / 255;
    final pg = rgba[i + 1] / 255;
    final pb = rgba[i + 2] / 255;
    final mx = math.max(pr, math.max(pg, pb));
    final mn = math.min(pr, math.min(pg, pb));
    final sat = mx == 0 ? 0.0 : (mx - mn) / mx;
    final light = (mx + mn) / 2;
    final mid = (1 - (light - 0.5).abs() * 1.6).clamp(0.0, 1.0).toDouble();
    final w = 0.05 + sat * mid;
    r += pr * w;
    g += pg * w;
    b += pb * w;
    total += w;
  }
  if (total == 0) return null;
  return Color.fromARGB(
    255,
    (r / total * 255).round().clamp(0, 255),
    (g / total * 255).round().clamp(0, 255),
    (b / total * 255).round().clamp(0, 255),
  );
}

/// Two gradient colors (top, bottom) for the player background.
List<Color> playerBackground({
  required Color? art,
  required bool dark,
  required Color fallbackTop,
  required Color fallbackBottom,
}) {
  if (art == null) return [fallbackTop, fallbackBottom];
  final hsl = HSLColor.fromColor(art);
  final h = hsl.hue;
  final s = hsl.saturation;
  final tinted = s >= 0.12;
  if (dark) {
    final satTop = tinted ? (s * 0.75).clamp(0.25, 0.85).toDouble() : 0.0;
    final satBottom = tinted ? (s * 0.6).clamp(0.2, 0.7).toDouble() : 0.0;
    return [
      HSLColor.fromAHSL(1, h, satTop, 0.30).toColor(),
      HSLColor.fromAHSL(1, h, satBottom, 0.09).toColor(),
    ];
  }
  final satTop = tinted ? (s * 0.6).clamp(0.2, 0.7).toDouble() : 0.0;
  return [
    HSLColor.fromAHSL(1, h, satTop, 0.80).toColor(),
    HSLColor.fromAHSL(1, h, tinted ? 0.25 : 0.0, 0.95).toColor(),
  ];
}
