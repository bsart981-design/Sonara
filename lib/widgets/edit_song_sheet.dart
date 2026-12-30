import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import 'album_art.dart';

Future<void> showEditSongSheet(BuildContext context, Song song) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.fromLTRB(
        12,
        0,
        12,
        28 + MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Material(
          color: Theme.of(sheetContext).colorScheme.surface,
          child: _EditSongSheet(song: song),
        ),
      ),
    ),
  );
}

class _EditSongSheet extends StatefulWidget {
  final Song song;
  const _EditSongSheet({required this.song});

  @override
  State<_EditSongSheet> createState() => _EditSongSheetState();
}

class _EditSongSheetState extends State<_EditSongSheet> {
  late final TextEditingController _title;
  late final TextEditingController _artist;
  late final TextEditingController _album;
  String? _pickedPath;
  bool _clearArt = false;
  bool _saving = false;

  String _clean(String v) =>
      (v == AppStrings.unknownMarker || v == '<unknown>') ? '' : v;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.song.title);
    _artist = TextEditingController(text: _clean(widget.song.artist));
    _album = TextEditingController(text: _clean(widget.song.album));
    for (final c in [_title, _artist, _album]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _album.dispose();
    super.dispose();
  }

  // ---- tools ----
  void _cleanTitle() {
    var t = _title.text.trim();
    t = t.replaceAll(
        RegExp(r'\.(mp3|m4a|wav|flac|ogg|aac)$', caseSensitive: false), '');
    t = t.replaceAll('_', ' ');
    t = t.replaceAll(RegExp(r'www\.[^\s]+', caseSensitive: false), '');
    t = t.replaceAll(
        RegExp(r'\b(mp3|official|audio|video|lyrics|hd|hq)\b',
            caseSensitive: false),
        '');
    t = t.replaceAll(RegExp(r'^[\d\s\.\-]+'), '');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    final parts = t.split(' - ');
    if (parts.length >= 2) {
      if (_artist.text.trim().isEmpty) _artist.text = parts.first.trim();
      t = parts.sublist(1).join(' - ').trim();
    }
    _title.text = t;
  }

  void _swap() {
    final t = _title.text;
    _title.text = _artist.text;
    _artist.text = t;
  }

  void _stripBrackets() {
    for (final c in [_title, _artist, _album]) {
      c.text = c.text
          .replaceAll(RegExp(r'[\(\[\{][^\)\]\}]*[\)\]\}]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
    }
  }

  void _titleCase() {
    for (final c in [_title, _artist, _album]) {
      c.text = c.text
          .split(' ')
          .map((w) => w.isEmpty
              ? w
              : w[0].toUpperCase() + w.substring(1).toLowerCase())
          .join(' ');
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null) return;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/custom_art');
    if (!await dir.exists()) await dir.create(recursive: true);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final dest = '${dir.path}/album_${widget.song.albumId}_$stamp.jpg';
    await File(picked.path).copy(dest);
    if (!mounted) return;
    setState(() {
      _pickedPath = dest;
      _clearArt = false;
    });
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _saving = true);
    final artist = _artist.text.trim();
    final album = _album.text.trim();
    await context.read<LibraryProvider>().saveEdit(
          song: widget.song,
          title: title,
          artist: artist.isEmpty ? AppStrings.unknownMarker : artist,
          album: album.isEmpty ? AppStrings.unknownMarker : album,
          artPath: _pickedPath,
          clearArt: _clearArt,
        );
    if (!mounted) return;
    context.read<PlayerProvider>().updateSongMeta(
          widget.song.id,
          title: title,
          artist: artist.isEmpty ? AppStrings.unknownMarker : artist,
        );
    Navigator.of(context).pop();
  }

  Future<void> _reset() async {
    setState(() => _saving = true);
    final library = context.read<LibraryProvider>();
    await library.clearEdit(widget.song.id);
    if (!mounted) return;
    for (final s in library.songs) {
      if (s.id == widget.song.id) {
        context.read<PlayerProvider>().updateSongMeta(
              s.id,
              title: s.title,
              artist: s.artist,
            );
        break;
      }
    }
    Navigator.of(context).pop();
  }

  String get _duration {
    final d = widget.song.duration;
    final m = d.inMinutes;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _fileName => widget.song.path.split('/').last;

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputAction action = TextInputAction.next,
    VoidCallback? onSubmitted,
  }) {
    return TextField(
      controller: controller,
      minLines: 1,
      maxLines: 2,
      textInputAction: action,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: () => controller.clear(),
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        filled: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final ar = lang == 'ar';
    final scheme = Theme.of(context).colorScheme;
    final hasEdit =
        context.watch<LibraryProvider>().editFor(widget.song.id) != null;
    final canSave = _title.text.trim().isNotEmpty && !_saving;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.edit_note, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  ar ? 'تعديل الأغنية' : 'Edit song',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                if (hasEdit)
                  Chip(
                    label: Text(ar ? 'معدّلة' : 'Edited',
                        style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // Live preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      if (_pickedPath != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(File(_pickedPath!),
                              width: 72, height: 72, fit: BoxFit.cover),
                        )
                      else if (_clearArt)
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.music_note,
                              size: 32, color: scheme.primary),
                        )
                      else
                        AlbumArt(
                          id: widget.song.albumId,
                          type: ArtworkType.ALBUM,
                          size: 72,
                          circle: false,
                          radius: 14,
                          decodeSize: 300,
                        ),
                      PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: Material(
                          color: scheme.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _saving ? null : _pickImage,
                            child: const Padding(
                              padding: EdgeInsets.all(5),
                              child: Icon(Icons.photo_camera,
                                  size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _title.text.trim().isEmpty
                              ? (ar ? 'بدون اسم' : 'Untitled')
                              : _title.text.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _artist.text.trim().isEmpty
                              ? (ar ? 'فنان غير معروف' : 'Unknown artist')
                              : _artist.text.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                        if (_album.text.trim().isNotEmpty)
                          Text(
                            _album.text.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _saving ? null : _pickImage,
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: Text(ar ? 'تغيير الصورة' : 'Change art'),
                ),
                if (!_clearArt)
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                              _clearArt = true;
                              _pickedPath = null;
                            }),
                    icon: const Icon(Icons.hide_image_outlined, size: 18),
                    label: Text(ar ? 'إزالة' : 'Remove'),
                  ),
              ],
            ),
            // Tools
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.auto_fix_high, size: 16),
                  label: Text(ar ? 'تنظيف الاسم' : 'Clean'),
                  onPressed: _saving ? null : _cleanTitle,
                ),
                ActionChip(
                  avatar: const Icon(Icons.swap_horiz, size: 16),
                  label: Text(ar ? 'تبديل' : 'Swap'),
                  onPressed: _saving ? null : _swap,
                ),
                ActionChip(
                  avatar: const Icon(Icons.format_clear, size: 16),
                  label: Text(ar ? 'حذف الأقواس' : 'No brackets'),
                  onPressed: _saving ? null : _stripBrackets,
                ),
                ActionChip(
                  avatar: const Icon(Icons.text_fields, size: 16),
                  label: Text(ar ? 'أحرف كبيرة' : 'Title case'),
                  onPressed: _saving ? null : _titleCase,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _field(
              controller: _title,
              label: ar ? 'اسم الأغنية' : 'Song title',
              icon: Icons.music_note,
            ),
            const SizedBox(height: 10),
            _field(
              controller: _artist,
              label: ar ? 'اسم الفنان' : 'Artist',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            _field(
              controller: _album,
              label: ar ? 'اسم الألبوم' : 'Album',
              icon: Icons.album_outlined,
              action: TextInputAction.done,
              onSubmitted: _save,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.timer_outlined, size: 16),
                  label: Text(_duration),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  avatar: const Icon(Icons.audio_file_outlined, size: 16),
                  label: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(_fileName,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _saving ? null : () => Navigator.of(context).pop(),
                    child: Text(ar ? 'إلغاء' : 'Cancel'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: canSave ? _save : null,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check),
                    label: Text(ar ? 'حفظ التعديل' : 'Save changes'),
                  ),
                ),
              ],
            ),
            if (hasEdit)
              TextButton.icon(
                onPressed: _saving ? null : _reset,
                icon: const Icon(Icons.restart_alt),
                label: Text(ar ? 'استعادة الأصلي' : 'Restore original'),
              ),
          ],
        ),
      ),
    );
  }
}
