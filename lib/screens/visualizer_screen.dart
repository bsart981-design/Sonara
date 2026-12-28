import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../widgets/audio_visualizer.dart';

class VisualizerScreen extends StatelessWidget {
  const VisualizerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;
    final ar = s.language == 'ar';
    final selected = s.visualizerType;

    return Scaffold(
      appBar: AppBar(
        title: Text(ar ? 'المؤثرات الصوتية المرئية' : 'Audio Visualizer'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
            ),
            child: Column(
              children: [
                AudioVisualizer(
                  type: selected,
                  color: scheme.primary,
                  playing: s.visualizerEnabled,
                  height: 130,
                ),
                const SizedBox(height: 10),
                Text(
                  selected.label,
                  style: TextStyle(
                    color: scheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(ar ? 'إظهار المؤثر في المشغل' : 'Show in player'),
            value: s.visualizerEnabled,
            onChanged: s.setVisualizerEnabled,
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: VisualizerType.values.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, i) {
              final type = VisualizerType.values[i];
              final active = type == selected;
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => s.setVisualizerType(type),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: active
                          ? scheme.primary
                          : scheme.onSurface.withValues(alpha: 0.15),
                      width: active ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: AudioVisualizer(
                          type: type,
                          color: scheme.primary,
                          height: 60,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (active)
                            Icon(Icons.check_circle,
                                size: 16, color: scheme.primary),
                          if (active) const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              type.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: active ? scheme.primary : Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
