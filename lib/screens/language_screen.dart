import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_languages.dart';
import '../l10n/l10n.dart';
import '../providers/settings_provider.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _query = '';

  Future<void> _choose(AppLanguage language) async {
    final settings = context.read<SettingsProvider>();
    await settings.setLanguage(language.code);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(L10n.tr('lang_changed', language.code))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lang = s.language;
    String t(String key) => L10n.tr(key, lang);
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();
    final list = kLanguages
        .where((l) =>
            q.isEmpty ||
            l.nativeName.toLowerCase().contains(q) ||
            l.englishName.toLowerCase().contains(q) ||
            l.code.contains(q))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(t('language'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            t('lang_sub'),
            style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.65)),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: t('lang_search'),
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final l in list)
            _LanguageTile(
              language: l,
              selected: l.code == lang,
              rtlLabel: t('lang_rtl'),
              onTap: () => _choose(l),
            ),
          const SizedBox(height: 12),
          Text(
            t('lang_note'),
            style: TextStyle(
              fontSize: 12,
              color: scheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final AppLanguage language;
  final bool selected;
  final String rtlLabel;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.rtlLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected
                ? scheme.primary.withValues(alpha: 0.14)
                : scheme.surface.withValues(alpha: 0.6),
            border: Border.all(
              color: selected
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.1),
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.16),
                ),
                child: Text(
                  language.code.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      language.nativeName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      language.rtl
                          ? '${language.englishName} • $rtlLabel'
                          : language.englishName,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) Icon(Icons.check_circle, color: scheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
