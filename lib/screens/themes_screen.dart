import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lang = s.language;
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tr('appearance', lang))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(AppStrings.tr('language', lang),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                  value: 'ar', label: Text(AppStrings.tr('arabic', lang))),
              ButtonSegment(
                  value: 'en', label: Text(AppStrings.tr('english', lang))),
            ],
            selected: {lang},
            onSelectionChanged: (v) => s.setLanguage(v.first),
          ),
          const SizedBox(height: 24),
          Text(AppStrings.tr('themes', lang),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (int i = 0; i < AppTheme.palettes.length; i++)
            _ThemeTile(
              palette: AppTheme.palettes[i],
              lang: lang,
              selected: i == s.themeIndex,
              onTap: () => s.setTheme(i),
            ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final SonaraPalette palette;
  final String lang;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.palette,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? p.primary : p.text.withValues(alpha: 0.15),
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Row(
            children: [
              for (final c in [p.primary, p.accent, p.surface])
                Container(
                  width: 28,
                  height: 28,
                  margin: const EdgeInsetsDirectional.only(end: 6),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.text.withValues(alpha: 0.25)),
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.name(lang),
                  style: TextStyle(
                    color: p.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: p.primary)
            ],
          ),
        ),
      ),
    );
  }
}
