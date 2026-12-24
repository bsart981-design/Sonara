import 'package:flutter/material.dart';

import '../../core/theme/studio_theme.dart';

/// Dark glass card with a thin gold border.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool glow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            kStudioGold.withValues(alpha: 0.14),
            Colors.white.withValues(alpha: 0.03),
          ],
        ),
        border: Border.all(
          color: kStudioGold.withValues(alpha: glow ? 0.55 : 0.25),
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: kStudioGold.withValues(alpha: 0.22),
                  blurRadius: 18,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
