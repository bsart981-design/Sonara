import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/theme/app_theme.dart';
import 'package:sonara/core/theme/player_style.dart';

void main() {
  test('every player style is used by at least one theme', () {
    final used = AppTheme.palettes.map((p) => p.style).toSet();
    expect(used, PlayerStyle.values.toSet());
  });
}
