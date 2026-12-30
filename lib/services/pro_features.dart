import 'dart:math';

import 'package:flutter/services.dart';

import '../models/song.dart';

class ProFeatures {
  ProFeatures._();

  static const _channel = MethodChannel('sonara/pro');

  /// خلط ذكي: ما في فنان يتكرر ورا بعض، والأغاني السمعتها قريب بتتأخر.
  static List<Song> smartShuffle(List<Song> songs,
      {List<int> recentlyPlayedIds = const []}) {
    final pool = List<Song>.of(songs)..shuffle(Random());
    final recent = recentlyPlayedIds.toSet();
    pool.sort((a, b) {
      final ra = recent.contains(a.id) ? 1 : 0;
      final rb = recent.contains(b.id) ? 1 : 0;
      return ra.compareTo(rb);
    });
    final result = <Song>[];
    final remaining = List<Song>.of(pool);
    String? lastArtist;
    while (remaining.isNotEmpty) {
      var index = remaining.indexWhere(
          (s) => s.artist.trim().toLowerCase() != lastArtist);
      if (index < 0) index = 0;
      final song = remaining.removeAt(index);
      result.add(song);
      lastArtist = song.artist.trim().toLowerCase();
    }
    return result;
  }

  /// مجموعات الأغاني المكررة: نفس الاسم والفنان ومدة قريبة.
  static List<List<Song>> duplicates(List<Song> songs) {
    final groups = <String, List<Song>>{};
    for (final s in songs) {
      final key =
          '${s.title.trim().toLowerCase()}|${s.artist.trim().toLowerCase()}|${s.durationMs ~/ 3000}';
      groups.putIfAbsent(key, () => []).add(s);
    }
    return groups.values.where((g) => g.length > 1).toList();
  }

  /// الأغاني المجهولة الاسم أو الفنان.
  static List<Song> unknownSongs(List<Song> songs) {
    bool unknown(String v) {
      final t = v.trim().toLowerCase();
      return t.isEmpty || t == '<unknown>' || t == 'unknown';
    }

    return songs.where((s) => unknown(s.title) || unknown(s.artist)).toList();
  }

  /// مواقيت الصلاة لليوم حسب خط العرض والطول، طريقة أم القرى تقريبًا.
  /// المفتاح اسم الصلاة والقيمة وقتها.
  static Map<String, DateTime> prayerTimes(
      DateTime date, double latitude, double longitude) {
    final times = <String, DateTime>{};
    final angles = <String, double>{
      'الفجر': 18.5,
      'الشروق': -0.833,
      'العصر': 0,
      'المغرب': -0.833,
      'العشاء': 17,
    };
    final noon = _solarNoon(date, longitude);
    times['الظهر'] = noon;
    for (final entry in angles.entries) {
      final isMorning = entry.key == 'الفجر' || entry.key == 'الشروق';
      final angle = entry.key == 'العصر'
          ? _asrAngle(date, latitude)
          : entry.value;
      final offset = _hourAngle(date, latitude, angle);
      if (offset == null) continue;
      times[entry.key] = isMorning
          ? noon.subtract(offset)
          : noon.add(offset);
    }
    return times;
  }

  /// أقرب أذان جاي، أو null لو خلصت صلوات اليوم.
  static MapEntry<String, DateTime>? nextPrayer(
      double latitude, double longitude) {
    final now = DateTime.now();
    final today = prayerTimes(now, latitude, longitude).entries
        .where((e) => e.key != 'الشروق' && e.value.isAfter(now))
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return today.isEmpty ? null : today.first;
  }

  static DateTime _solarNoon(DateTime date, double longitude) {
    final dayOfYear =
        date.difference(DateTime(date.year)).inDays + 1;
    final b = 2 * pi * (dayOfYear - 81) / 364;
    final eot = 9.87 * sin(2 * b) - 7.53 * cos(b) - 1.5 * sin(b);
    final tzOffset = date.timeZoneOffset.inMinutes / 60;
    final noonHours = 12 - longitude / 15 + tzOffset - eot / 60;
    return DateTime(date.year, date.month, date.day)
        .add(Duration(minutes: (noonHours * 60).round()));
  }

  static double _declination(DateTime date) {
    final dayOfYear =
        date.difference(DateTime(date.year)).inDays + 1;
    return -23.44 * cos(2 * pi * (dayOfYear + 10) / 365);
  }

  static double _asrAngle(DateTime date, double latitude) {
    final decl = _declination(date);
    final altitude =
        atan(1 / (1 + tan((latitude - decl).abs() * pi / 180)));
    return altitude * 180 / pi;
  }

  static Duration? _hourAngle(
      DateTime date, double latitude, double angleDeg) {
    final decl = _declination(date) * pi / 180;
    final lat = latitude * pi / 180;
    final angle = angleDeg * pi / 180;
    final cosH =
        (-sin(angle) - sin(lat) * sin(decl)) / (cos(lat) * cos(decl));
    if (cosH < -1 || cosH > 1) return null;
    final hours = acos(cosH) * 180 / pi / 15;
    return Duration(minutes: (hours * 60).round());
  }

  /// فلاش وضع الزفة.
  static Future<void> setTorch(bool on) async {
    try {
      await _channel.invokeMethod('torch', {'on': on});
    } on PlatformException {
      // الجهاز ما فيه فلاش
    } on MissingPluginException {
      // لسه ما ربطنا الجانب الأصلي
    }
  }

  /// قص مقطع 30 ثانية من أغنية ومشاركتو، بيرجع مسار الملف المقصوص.
  static Future<String?> trimClip(
      String path, Duration start, Duration length) async {
    try {
      return await _channel.invokeMethod<String>('trimClip', {
        'path': path,
        'startMs': start.inMilliseconds,
        'lengthMs': length.inMilliseconds,
      });
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
