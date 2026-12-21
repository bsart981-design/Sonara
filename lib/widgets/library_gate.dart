import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';

/// Shows loading / permission / error / empty states, otherwise [builder].
class LibraryGate extends StatelessWidget {
  final Widget Function(BuildContext context, LibraryProvider lib) builder;

  const LibraryGate({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final lang = context.watch<SettingsProvider>().language;

    if (lib.status == LibraryStatus.loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppStrings.tr('loading_library', lang)),
          ],
        ),
      );
    }
    if (lib.status == LibraryStatus.needsPermission) {
      return _Message(
        icon: Icons.lock_outline,
        title: AppStrings.tr('permission_title', lang),
        body:
            '${AppStrings.tr('permission_body', lang)}\n\n${AppStrings.tr('permission_help', lang)}',
        buttonLabel: AppStrings.tr('grant_permission', lang),
        onPressed: () => lib.refresh(ask: true),
      );
    }
    if (lib.status == LibraryStatus.error) {
      return _Message(
        icon: Icons.error_outline,
        title: AppStrings.tr('error_title', lang),
        body: lib.errorMessage,
        buttonLabel: AppStrings.tr('retry', lang),
        onPressed: () => lib.refresh(ask: true),
      );
    }
    if (lib.songs.isEmpty) {
      return _Message(
        icon: Icons.music_off_outlined,
        title: AppStrings.tr('no_songs', lang),
        body: AppStrings.tr('no_songs_body', lang),
        buttonLabel: AppStrings.tr('refresh', lang),
        onPressed: () => lib.refresh(ask: true),
      );
    }
    return builder(context, lib);
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _Message({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(body, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
