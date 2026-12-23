import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/feature_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';
import '../widgets/theme_preview.dart';

class ThemesScreen extends StatefulWidget {
  const ThemesScreen({super.key});

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  late final PageController _pc;
  late double _page;

  @override
  void initState() {
    super.initState();
    final start = context.read<SettingsProvider>().themeIndex;
    _page = start.toDouble();
    _pc = PageController(initialPage: start, viewportFraction: 0.62)
      ..addListener(() {
        final p = _pc.page;
        if (p != null && mounted) setState(() => _page = p);
      });
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lang = s.language;
    final palettes = AppTheme.palettes;
    final current = s.palette;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('appearance', lang))),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                FeatureStrings.tr('themes_hint', lang),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: PageView.builder(
                  controller: _pc,
                  itemCount: palettes.length,
                  onPageChanged: (i) => s.setTheme(i),
                  itemBuilder: (context, i) {
                    final delta = _page - i;
                    final a = delta.abs().clamp(0.0, 1.0).toDouble();
                    final m = Matrix4.identity()
                      ..setEntry(3, 2, 0.0014)
                      ..rotateY(delta.clamp(-1.0, 1.0).toDouble() * 0.65);
                    return Transform(
                      alignment: Alignment.center,
                      transform: m,
                      child: Transform.scale(
                        scale: 1 - 0.14 * a,
                        child: Opacity(
                          opacity: 1 - 0.5 * a,
                          child: _CoverCard(
                            palette: palettes[i],
                            lang: lang,
                            selected: i == s.themeIndex,
                            onTap: () => _pc.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOut,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Text(
              current.name(lang),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              FeatureStrings.tr('style_${current.style.name}', lang),
              style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < palettes.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == s.themeIndex ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == s.themeIndex
                          ? scheme.primary
                          : scheme.onSurface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _CoverCard extends StatelessWidget {
  final SonaraPalette palette;
  final String lang;
  final bool selected;
  final VoidCallback onTap;

  const _CoverCard({
    required this.palette,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: selected
                ? palette.primary
                : palette.text.withValues(alpha: 0.18),
            width: selected ? 3 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ThemePreview(palette: palette),
                    if (selected)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Icon(Icons.check_circle, color: palette.primary),
                      ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                color: palette.surface,
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Text(
                  palette.name(lang),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
