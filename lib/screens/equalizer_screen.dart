import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/eq_strings.dart';
import '../core/theme/studio_theme.dart';
import '../core/utils/eq_presets.dart';
import '../models/eq_user_preset.dart';
import '../providers/equalizer_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/eq/eq_band_slider.dart';
import '../widgets/eq/eq_curve.dart';
import '../widgets/eq/glass_card.dart';
import '../widgets/eq/name_dialog.dart';

typedef _T = String Function(String key);

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  bool _advancedOpen = false;

  static const TextStyle _tiny = TextStyle(fontSize: 10, color: Colors.white54);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EqualizerProvider>().ensureLoaded();
    });
  }

  static String _hz(double f) => f >= 1000
      ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)}k'
      : f.round().toString();

  static IconData _presetIcon(String id) => switch (id) {
        'normal' => Icons.tune,
        'rock' => Icons.bolt,
        'pop' => Icons.music_note,
        'jazz' => Icons.headphones,
        'classical' => Icons.piano,
        'hiphop' => Icons.mic,
        'bass' => Icons.speaker,
        'acoustic' => Icons.library_music,
        'dance' => Icons.nightlife,
        _ => Icons.equalizer,
      };

  @override
  Widget build(BuildContext context) {
    final eq = context.watch<EqualizerProvider>();
    final lang = context.watch<SettingsProvider>().language;
    return Theme(
      data: studioTheme(),
      child: Builder(builder: (ctx) => _body(ctx, eq, lang)),
    );
  }

  Widget _body(BuildContext context, EqualizerProvider eq, String lang) {
    String t(String key) => EqStrings.tr(key, lang);
    final loaded = eq.loaded;
    return Scaffold(
      backgroundColor: kStudioBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -1.1),
            radius: 1.3,
            colors: [Color(0xFF2B2006), kStudioBlack],
            stops: [0.0, 0.65],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _header(context, eq, t),
              Expanded(
                child: loaded
                    ? _content(context, eq, t)
                    : _unavailable(eq, t),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: loaded ? _footer(context, eq, t) : null,
    );
  }

  // ---------- header ----------
  Widget _header(BuildContext context, EqualizerProvider eq, _T t) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: kStudioGold),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const Icon(
                  Icons.headphones,
                  size: 38,
                  color: kStudioGold,
                  shadows: [Shadow(color: kStudioGold, blurRadius: 18)],
                ),
                const SizedBox(height: 2),
                Text(
                  t('title'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: kStudioGold,
                  ),
                ),
                const SizedBox(height: 6),
                _StatusChip(status: eq.status, label: _statusLabel(eq, t)),
              ],
            ),
          ),
          SizedBox(
            width: 96,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: eq.loaded
                  ? TextButton.icon(
                      onPressed: eq.resetBands,
                      icon: const Icon(Icons.restart_alt, size: 18),
                      label: Text(t('reset')),
                      style: TextButton.styleFrom(foregroundColor: kStudioGold),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(EqualizerProvider eq, _T t) => switch (eq.status) {
        EqStatus.active => t('status_active'),
        EqStatus.off => t('status_off'),
        EqStatus.original => t('status_original'),
        EqStatus.unavailable => t('status_unavailable'),
      };

  // ---------- unavailable ----------
  Widget _unavailable(EqualizerProvider eq, _T t) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: eq.loading
            ? const CircularProgressIndicator()
            : GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.equalizer, size: 56, color: kStudioGold),
                    const SizedBox(height: 14),
                    Text(t('unavail_body'), textAlign: TextAlign.center),
                    if (eq.failed) ...[
                      const SizedBox(height: 8),
                      Text(
                        t('unavail_failed'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: eq.ensureLoaded,
                      style: FilledButton.styleFrom(
                        backgroundColor: kStudioGold,
                        foregroundColor: Colors.black,
                      ),
                      child: Text(t('retry')),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  // ---------- content ----------
  Widget _content(BuildContext context, EqualizerProvider eq, _T t) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _masterCard(eq, t),
        const SizedBox(height: 12),
        _curveCard(eq, t),
        const SizedBox(height: 16),
        Opacity(
          opacity: eq.enabled ? 1.0 : 0.45,
          child: IgnorePointer(
            ignoring: !eq.enabled,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.star, t('presets')),
                const SizedBox(height: 8),
                _presets(context, eq, t),
                const SizedBox(height: 16),
                _bandsCard(eq, t),
                const SizedBox(height: 16),
                _sectionTitle(Icons.settings, t('fx_title')),
                const SizedBox(height: 8),
                _FxCard(
                  icon: Icons.speaker,
                  title: t('fx_bass'),
                  subtitle: t('fx_bass_sub'),
                  on: eq.bassOn,
                  amount: eq.bass,
                  amountLabel: t('intensity'),
                  onToggle: eq.setBassOn,
                  onAmount: eq.setBass,
                ),
                const SizedBox(height: 10),
                _FxCard(
                  icon: Icons.graphic_eq,
                  title: t('fx_treble'),
                  subtitle: t('fx_treble_sub'),
                  on: eq.trebleOn,
                  amount: eq.treble,
                  amountLabel: t('intensity'),
                  onToggle: eq.setTrebleOn,
                  onAmount: eq.setTreble,
                ),
                const SizedBox(height: 10),
                _FxCard(
                  icon: Icons.speed,
                  title: t('fx_loud'),
                  subtitle: t('fx_loud_sub'),
                  on: eq.loudnessOn,
                  amount: eq.loudness,
                  amountLabel: t('intensity'),
                  onToggle: eq.setLoudnessOn,
                  onAmount: eq.setLoudness,
                  supported: eq.loudnessSupported,
                  unsupportedText: t('unsupported'),
                ),
                const SizedBox(height: 10),
                _laterCard(t),
                const SizedBox(height: 16),
                _advancedCard(context, eq, t),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: kStudioGold, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: kStudioGold,
          ),
        ),
      ],
    );
  }

  Widget _masterCard(EqualizerProvider eq, _T t) {
    return GlassCard(
      glow: eq.status == EqStatus.active,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  eq.enabled ? t('master_on') : t('master_off'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Switch(value: eq.enabled, onChanged: eq.setEnabled),
            ],
          ),
          if (eq.enabled) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text(t('ab_enhanced')),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text(t('ab_original')),
                  ),
                ],
                selected: {eq.original},
                onSelectionChanged: (Set<bool> s) => eq.setOriginal(s.first),
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: kStudioGold,
                  selectedForegroundColor: Colors.black,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _curveCard(EqualizerProvider eq, _T t) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.show_chart, color: kStudioGold, size: 20),
              const SizedBox(width: 8),
              Text(
                t('curve_title'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: kStudioGold,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('curve_note'),
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: EqCurve(
              hz: eq.frequencies,
              gains: eq.curveGains,
              minDb: eq.minDb,
              maxDb: eq.maxDb,
              active: eq.status == EqStatus.active,
            ),
          ),
        ],
      ),
    );
  }

  Widget _presets(BuildContext context, EqualizerProvider eq, _T t) {
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final id in kEqPresetOrder)
            _PresetCard(
              icon: _presetIcon(id),
              label: t('p_$id'),
              selected: eq.presetId == id,
              onTap: () => eq.selectPreset(id),
            ),
          for (final u in eq.userPresets)
            _PresetCard(
              icon: Icons.bookmark,
              label: u.name,
              selected: eq.presetId == 'user:${u.id}',
              onTap: () => eq.selectPreset('user:${u.id}'),
              onLongPress: () => _userMenu(context, eq, u, t),
            ),
          _PresetCard(
            icon: Icons.add,
            label: t('save_new'),
            selected: false,
            onTap: () => _savePreset(context, eq, t),
          ),
        ],
      ),
    );
  }

  Widget _bandsCard(EqualizerProvider eq, _T t) {
    final hz = eq.frequencies;
    final gains = eq.baseGains;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.graphic_eq, color: kStudioGold, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${t('bands')} (${eq.bandCount})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: kStudioGold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            t('bands_hint'),
            style: const TextStyle(fontSize: 12, color: Colors.white54),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox(
              height: 250,
              child: Row(
                children: [
                  SizedBox(
                    width: 30,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 26),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('+${eq.maxDb.round()}', style: _tiny),
                          const Text('0', style: _tiny),
                          Text('${eq.minDb.round()}', style: _tiny),
                        ],
                      ),
                    ),
                  ),
                  for (var i = 0; i < hz.length && i < gains.length; i++)
                    Expanded(
                      child: EqBandSlider(
                        value: gains[i],
                        min: eq.minDb,
                        max: eq.maxDb,
                        label: _hz(hz[i]),
                        onChanged: (v) => eq.setBand(i, v),
                        onReset: () => eq.setBand(i, 0),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _laterCard(_T t) {
    return GlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: kStudioGold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('later_title'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  t('later_body'),
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  t('limits_note'),
                  style: const TextStyle(fontSize: 12, color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _advancedCard(BuildContext context, EqualizerProvider eq, _T t) {
    return GlassCard(
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _advancedOpen = !_advancedOpen),
            child: Row(
              children: [
                const Icon(Icons.tune, color: kStudioGold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    t('advanced'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: _advancedOpen ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.expand_more, color: kStudioGold),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: _advancedOpen
                ? _advancedContent(context, eq, t)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _advancedContent(BuildContext context, EqualizerProvider eq, _T t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          '${t('preamp')}: ${eq.preamp.toStringAsFixed(1)} dB',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Slider(
            value: eq.preamp.clamp(-kEqRangeDb, kEqRangeDb).toDouble(),
            min: -kEqRangeDb,
            max: kEqRangeDb,
            divisions: 48,
            onChanged: eq.setPreamp,
          ),
        ),
        Text(
          '${t('engine_bands')}: ${eq.bandCount}  •  '
          '${eq.deviceMinDb.round()}…+${eq.deviceMaxDb.round()} dB',
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
        const SizedBox(height: 14),
        Text(
          t('profiles'),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: kStudioGold,
          ),
        ),
        if (eq.userPresets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              t('profiles_empty'),
              style: const TextStyle(color: Colors.white54),
            ),
          )
        else
          for (final u in eq.userPresets)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bookmark, color: kStudioGold),
              title: Text(u.name),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, size: 20),
                    onPressed: () => _rename(context, eq, u, t),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => _confirmDelete(context, eq, u, t),
                  ),
                ],
              ),
              onTap: () => eq.selectPreset('user:${u.id}'),
            ),
      ],
    );
  }

  // ---------- footer ----------
  Widget _footer(BuildContext context, EqualizerProvider eq, _T t) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        color: kStudioBlack,
        border: Border(
          top: BorderSide(color: kStudioGold.withValues(alpha: 0.25)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: eq.resetAll,
                icon: const Icon(Icons.restart_alt),
                label: Text(t('restore_defaults')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: kStudioGold,
                  side: BorderSide(color: kStudioGold.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: FilledButton.icon(
                onPressed: () => _savePreset(context, eq, t),
                icon: const Icon(Icons.save),
                label: Text(t('save_preset')),
                style: FilledButton.styleFrom(
                  backgroundColor: kStudioGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- actions ----------
  void _toast(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _savePreset(
    BuildContext context,
    EqualizerProvider eq,
    _T t,
  ) async {
    final name = await showNameDialog(
      context,
      title: t('save_preset'),
      hint: t('name_hint'),
      okLabel: t('save'),
      cancelLabel: t('cancel'),
      initial: t('default_name'),
    );
    if (name == null || !context.mounted) return;
    await eq.saveUserPreset(name);
    if (!context.mounted) return;
    _toast(context, t('saved'));
  }

  Future<void> _rename(
    BuildContext context,
    EqualizerProvider eq,
    EqUserPreset u,
    _T t,
  ) async {
    final name = await showNameDialog(
      context,
      title: t('rename'),
      hint: t('name_hint'),
      okLabel: t('save'),
      cancelLabel: t('cancel'),
      initial: u.name,
    );
    if (name == null) return;
    await eq.renameUserPreset(u.id, name);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    EqualizerProvider eq,
    EqUserPreset u,
    _T t,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t('delete_confirm')),
        content: Text(u.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(t('delete')),
          ),
        ],
      ),
    );
    if (ok == true) await eq.deleteUserPreset(u.id);
  }

  Future<void> _userMenu(
    BuildContext context,
    EqualizerProvider eq,
    EqUserPreset u,
    _T t,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: kStudioCard,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: kStudioGold),
              title: Text(t('rename')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _rename(context, eq, u, t);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sync, color: kStudioGold),
              title: Text(t('update')),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await eq.updateUserPreset(u.id);
                if (context.mounted) _toast(context, t('updated'));
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: kStudioGold),
              title: Text(t('delete')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _confirmDelete(context, eq, u, t);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final EqStatus status;
  final String label;

  const _StatusChip({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    final active = status == EqStatus.active;
    final color = switch (status) {
      EqStatus.active => kStudioGold,
      EqStatus.original => Colors.lightBlueAccent,
      _ => Colors.white38,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PulseDot(color: color, pulsing: active),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  final bool pulsing;

  const _PulseDot({required this.color, required this.pulsing});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulsing) _c.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pulsing != widget.pulsing) {
      if (widget.pulsing) {
        _c.repeat(reverse: true);
      } else {
        _c.stop();
        _c.value = 1;
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final a = widget.pulsing ? 0.4 + 0.6 * _c.value : 1.0;
        return Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: a),
            boxShadow: widget.pulsing
                ? [BoxShadow(color: widget.color, blurRadius: 8 * a)]
                : null,
          ),
        );
      },
    );
  }
}

class _PresetCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _PresetCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 82,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: selected
                ? kStudioGold.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.04),
            border: Border.all(
              color: selected ? kStudioGold : Colors.white24,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: kStudioGold.withValues(alpha: 0.35),
                      blurRadius: 16,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 30,
                      color: selected ? kStudioGold : Colors.white70,
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected ? kStudioGold : Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Icon(Icons.check_circle, size: 16, color: kStudioGold),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FxCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool on;
  final double amount;
  final String amountLabel;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onAmount;
  final bool supported;
  final String unsupportedText;

  const _FxCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.on,
    required this.amount,
    required this.amountLabel,
    required this.onToggle,
    required this.onAmount,
    this.supported = true,
    this.unsupportedText = '',
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      glow: on && supported,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kStudioGold, width: 2),
                  color: kStudioGold.withValues(alpha: 0.12),
                ),
                child: Icon(icon, color: kStudioGold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      supported ? subtitle : unsupportedText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: on && supported,
                onChanged: supported ? onToggle : null,
              ),
            ],
          ),
          if (on && supported)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Text(
                    amountLabel,
                    style: const TextStyle(fontSize: 12, color: Colors.white60),
                  ),
                  Expanded(
                    child: Slider(value: amount, onChanged: onAmount),
                  ),
                  SizedBox(
                    width: 42,
                    child: Text(
                      '${(amount * 100).round()}%',
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
