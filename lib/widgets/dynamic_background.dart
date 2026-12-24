import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/color_utils.dart';
import '../services/art_color_service.dart';

/// Gradient background that follows the main color of the album cover.
class DynamicBackground extends StatefulWidget {
  final int albumId;
  final SonaraPalette palette;
  final bool enabled;
  final Widget child;

  const DynamicBackground({
    super.key,
    required this.albumId,
    required this.palette,
    required this.enabled,
    required this.child,
  });

  @override
  State<DynamicBackground> createState() => _DynamicBackgroundState();
}

class _DynamicBackgroundState extends State<DynamicBackground> {
  Color? _art;
  int _requested = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DynamicBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.albumId != widget.albumId ||
        oldWidget.enabled != widget.enabled) {
      _load();
    }
  }

  Future<void> _load() async {
    if (!widget.enabled) {
      if (_art != null) setState(() => _art = null);
      return;
    }
    final id = widget.albumId;
    _requested = id;
    final color = await ArtColorService.instance.colorFor(id);
    if (!mounted || _requested != id) return;
    setState(() => _art = color);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final colors = playerBackground(
      art: _art,
      dark: p.brightness == Brightness.dark,
      fallbackTop: p.primary.withValues(alpha: 0.28),
      fallbackBottom: p.background,
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: widget.child,
    );
  }
}
