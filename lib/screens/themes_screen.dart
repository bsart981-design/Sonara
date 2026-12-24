import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/feature_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/player_provider.dart';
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
    _pc = PageController(initialPage: start, viewportFraction: 0.64)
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
    final albumId =
        context.select<PlayerProvider, int?>((p) => p.currentSong?.albumId);
    final lang = s.language;
    final palettes = AppTheme.palettes;
    final scheme = Theme.of(context).colorScheme;
    String t(String key) => FeatureStrings.tr(key, lang);

    final selectedPage = _page.round().clamp(0, palettes.length - 1);
    final shown = palettes[selectedPage];
    final isCurrent = selectedPage == s.themeIndex;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('appearance', lang))),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                t('themes_hint'),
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
                  itemBuilder: (context, i) {
                    final delta = _page - i;
                    final a = delta.abs().clamp(0.0, 1.0).toDouble();
                    final m = Matrix4.identity()
                      ..setEntry(3, 2, 0.0014)
                      ..rotateY(delta.clamp(-1.0, 1.0).toDouble() * 0.6);
                    return Transform(
                      alignment: Alignment.center,
                      transform: m,
                      child: Transform.scale(
                        scale: 1 - 0.12 * a,
                        child: Opacity(
                          opacity: 1 - 0.45 * a,
                          child: _CoverCard(
                            palette: palettes[i],
                            lang: lang,
                            albumId: albumId,
                            isCurrent: i == s.themeIndex,
                            currentLabel: t('current_theme'),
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
              shown.name(lang),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              t('style_${shown.style.name}'),
              style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.65)),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final c in [shown.primary, shown.accent, shown.surface])
                  Container(
                    width: 22,
                    height: 22,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.onSurface.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < palettes.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == selectedPage ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == selectedPage
                          ? scheme.primary
                          : scheme.onSurface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: isCurrent ? null : () => s.setTheme(selectedPage),
                  icon: Icon(isCurrent ? Icons.check : Icons.palette_outlined),
                  label: Text(
                    isCurrent ? t('current_theme') : t('apply_theme'),
                  ),
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(t('dynamic_bg')),
              subtitle: Text(t('dynamic_bg_sub')),
              value: s.dynamicBackground,
              onChanged: s.setDynamicBackground,
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverCard extends StatelessWidget {
  final SonaraPalette palette;
  final String lang;
  final int? albumId;
  final bool isCurrent;
  final String currentLabel;
  final VoidCallback onTap;

  const _CoverCard({
    required this.palette,
    required this.lang,
    required this.albumId,
    required this.isCurrent,
    required this.currentLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: isCurrent
                ? palette.primary
                : palette.text.withValues(alpha: 0.18),
            width: isCurrent ? 3 : 1,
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
                    ThemePreview(palette: palette, albumId: albumId),
                    if (isCurrent)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            currentLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: palette.brightness == Brightness.dark
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ),
                        ),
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
