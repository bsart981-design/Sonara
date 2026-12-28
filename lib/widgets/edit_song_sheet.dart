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
        borderRadius: BorderRadius.circular(24),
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
  String? _pickedPath;
  bool _clearArt = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.song.title);
    final artist = widget.song.artist;
    _artist = TextEditingController(
      text: (artist == AppStrings.unknownMarker || artist == '<unknown>')
          ? ''
          : artist,
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    super.dispose();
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
    final dest =
        '${dir.path}/album_${widget.song.albumId}_$stamp.jpg';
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
    await context.read<LibraryProvider>().saveEdit(
          song: widget.song,
          title: title,
          artist: artist.isEmpty ? AppStrings.unknownMarker : artist,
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

  @override
  Widget build(BuildContext context) {
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final ar = lang == 'ar';
    final scheme = Theme.of(context).colorScheme;
    final hasEdit =
        context.watch<LibraryProvider>().editFor(widget.song.id) != null;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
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
            const SizedBox(height: 10),
            Text(
              ar ? 'تعديل الأغنية' : 'Edit song',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Center(
              child: Stack(
                children: [
                  if (_pickedPath != null)
                    ClipOval(
                      child: Image.file(
                        File(_pickedPath!),
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                      ),
                    )
                  else if (_clearArt)
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.music_note,
                          size: 36, color: scheme.primary),
                    )
                  else
                    AlbumArt(
                      id: widget.song.albumId,
                      type: ArtworkType.ALBUM,
                      size: 84,
                      circle: true,
                      radius: 42,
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
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.photo_camera,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: _saving ? null : _pickImage,
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label:
                      Text(ar ? 'تغيير الصورة' : 'Change art'),
                ),
                if (!_clearArt)
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => setState(() {
                              _clearArt = true;
                              _pickedPath = null;
                            }),
                    child: Text(ar ? 'إزالة الصورة' : 'Remove art'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _title,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: ar ? 'اسم الأغنية' : 'Song title',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _artist,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: ar ? 'اسم الفنان' : 'Artist',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(ar ? 'حفظ' : 'Save'),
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
