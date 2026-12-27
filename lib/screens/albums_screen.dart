import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_strings.dart';
import '../providers/settings_provider.dart';
import '../widgets/album_art.dart';
import '../widgets/library_gate.dart';
import 'song_list_screen.dart';

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final isArabic = lang.toString().contains('ar');
    return SafeArea(child: Column(children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(AppStrings.tr('nav_albums', lang),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ),
      ),
      Expanded(child: LibraryGate(builder: (context, lib) {
        final albums = lib.albums;
        return RefreshIndicator(
          onRefresh: lib.refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: (albums.length / 4).ceil(),
            itemBuilder: (context, g) {
              final group = albums.skip(g * 4).take(4).toList();
              return Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (int i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: i < group.length
                        ? _card(context, group[i], lang)
                        : const SizedBox()),
                  ],
                ]),
                if (g == 0 && albums.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _Marquee(albums: albums, lang: lang, isArabic: isArabic),
                ],
                if (group.length == 4) ...[
                  const SizedBox(height: 14),
                  _card(context, group[3], lang, large: true),
                ],
                const SizedBox(height: 20),
              ]);
            },
          ),
        );
      })),
    ]));
  }

  Widget _card(BuildContext context, dynamic a, dynamic lang,
      {bool large = false}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => openAlbumSongs(context, a, lang),
      child: LayoutBuilder(builder: (context, box) {
        final name = AppStrings.nameOrUnknown(a.name, lang);
        final artist = AppStrings.nameOrUnknown(a.artist, lang);
        if (!large) {
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AlbumArt(id: a.id, type: ArtworkType.ALBUM, size: box.maxWidth,
                circle: false, radius: 16, decodeSize: 400),
            const SizedBox(height: 6),
            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            Text(artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12)),
          ]);
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: box.maxWidth, height: box.maxWidth * 9 / 16,
            child: Stack(fit: StackFit.expand, children: [
              ClipRect(child: Align(alignment: Alignment.center,
                child: AlbumArt(id: a.id, type: ArtworkType.ALBUM,
                    size: box.maxWidth, circle: false, radius: 0,
                    decodeSize: 800))),
              const DecoratedBox(decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter, end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black87]))),
              PositionedDirectional(start: 14, bottom: 12, end: 14,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(artist, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70)),
                  ])),
            ]),
          ),
        );
      }),
    );
  }
}

class _Marquee extends StatefulWidget {
  final List<dynamic> albums;
  final dynamic lang;
  final bool isArabic;
  const _Marquee({required this.albums, required this.lang,
      required this.isArabic});
  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee> {
  final _c = ScrollController();
  bool _run = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }
  Future<void> _loop() async {
    while (_run && mounted && _c.hasClients) {
      final max = _c.position.maxScrollExtent;
      if (max <= 0) return;
      await _c.animateTo(max,
          duration: Duration(milliseconds: ((max - _c.offset) * 28).round()),
          curve: Curves.linear);
      if (!_run || !mounted) return;
      _c.jumpTo(0);
    }
  }
  @override
  void dispose() { _run = false; _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final items = [...widget.albums, ...widget.albums];
    return SizedBox(height: 28, child: ListView.builder(
      controller: _c, scrollDirection: Axis.horizontal,
      reverse: widget.isArabic,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, i) => InkWell(
        onTap: () => openAlbumSongs(context, items[i], widget.lang),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Center(child: Text(
            '🎵  ${AppStrings.nameOrUnknown(items[i].name, widget.lang)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ),
      ),
    ));
  }
}
