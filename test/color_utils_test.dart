import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/utils/color_utils.dart';

void main() {
  test('dominant color of a red image is a saturated red', () {
    final px = Uint8List.fromList(
      List<int>.generate(
        16,
        (i) => (i % 4 == 0 || i % 4 == 3) ? 255 : 0,
      ),
    );
    final c = dominantColorFromRgba(px);
    expect(c, isNotNull);
    final hsl = HSLColor.fromColor(c!);
    expect(hsl.saturation, greaterThan(0.9));
    expect(hsl.lightness, closeTo(0.5, 0.05));
  });

  test('dark background is dark and follows the hue', () {
    final colors = playerBackground(
      art: Colors.red,
      dark: true,
      fallbackTop: Colors.black,
      fallbackBottom: Colors.black,
    );
    expect(HSLColor.fromColor(colors.first).lightness, closeTo(0.30, 0.03));
    expect(HSLColor.fromColor(colors.last).lightness, lessThan(0.15));
  });

  test('missing art falls back to the given colors', () {
    final colors = playerBackground(
      art: null,
      dark: true,
      fallbackTop: Colors.white,
      fallbackBottom: Colors.black,
    );
    expect(colors, [Colors.white, Colors.black]);
  });

  test('gray art is not tinted', () {
    final colors = playerBackground(
      art: Colors.grey,
      dark: true,
      fallbackTop: Colors.black,
      fallbackBottom: Colors.black,
    );
    expect(HSLColor.fromColor(colors.first).saturation, lessThan(0.1));
  });
}
