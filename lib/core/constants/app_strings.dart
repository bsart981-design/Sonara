/// Simple in-app localization (English + Arabic).
class AppStrings {
  AppStrings._();

  /// Value Android returns when a tag is missing.
  static const String unknownMarker = '<unknown>';

  static const Map<String, Map<String, String>> _data = {
    'en': {
      'appearance': 'Appearance & Themes',
      'themes': 'Themes',
      'language': 'Language',
      'english': 'English',
      'arabic': 'العربية',
      'selected': 'Selected',
      'tagline': 'Feel the vinyl',
      'nav_home': 'Home',
      'nav_songs': 'Songs',
      'nav_albums': 'Albums',
      'nav_artists': 'Artists',
      'nav_search': 'Search',
      'albums': 'Albums',
      'recent': 'Recently added',
      'favorites': 'Favorites',
      'all_songs': 'All songs',
      'see_all': 'See all',
      'songs_word': 'songs',
      'albums_word': 'albums',
      'loading_library': 'Scanning your music…',
      'permission_title': 'Music access needed',
      'permission_body':
          'SONARA needs permission to read the audio files on your phone. Nothing leaves your device.',
      'permission_help':
          'If the dialog does not appear, enable the music/audio permission for SONARA in Android Settings > Apps.',
      'grant_permission': 'Grant access',
      'no_songs': 'No songs found',
      'no_songs_body':
          'Add music files to your phone, then pull down to refresh.',
      'refresh': 'Refresh',
      'error_title': 'Could not read your library',
      'retry': 'Try again',
      'sort': 'Sort',
      'sort_title': 'Title',
      'sort_date': 'Date added',
      'sort_artist': 'Artist',
      'search_hint': 'Search songs, artists, albums',
      'search_start': 'Type to search your music',
      'no_results': 'No results',
      'no_favorites': 'Tap the heart on a song to add it here.',
      'no_recent': 'Nothing here yet.',
      'playback_soon': 'Playback arrives in phase 3',
      'unknown': 'Unknown',
      'now_playing': 'Now playing',
      'nothing_playing': 'Nothing is playing',
      'volume': 'Volume',
      'speed': 'Speed',
      'shuffle': 'Shuffle',
      'repeat': 'Repeat',
    },
    'ar': {
      'appearance': 'المظهر والثيمات',
      'themes': 'الثيمات',
      'language': 'اللغة',
      'english': 'English',
      'arabic': 'العربية',
      'selected': 'محدد',
      'tagline': 'اشعر بالأسطوانة',
      'nav_home': 'الرئيسية',
      'nav_songs': 'الأغاني',
      'nav_albums': 'الألبومات',
      'nav_artists': 'الفنانون',
      'nav_search': 'بحث',
      'albums': 'الألبومات',
      'recent': 'أضيف حديثاً',
      'favorites': 'المفضلة',
      'all_songs': 'جميع الأغاني',
      'see_all': 'عرض الكل',
      'songs_word': 'أغنية',
      'albums_word': 'ألبوم',
      'loading_library': 'جارٍ فحص الموسيقى…',
      'permission_title': 'نحتاج إذن الوصول للموسيقى',
      'permission_body':
          'يحتاج SONARA إلى إذن لقراءة ملفات الصوت في هاتفك. لا يتم رفع أي شيء خارج جهازك.',
      'permission_help':
          'لو لم تظهر نافذة الإذن، فعّل إذن الموسيقى والصوت لتطبيق SONARA من إعدادات أندرويد > التطبيقات.',
      'grant_permission': 'منح الإذن',
      'no_songs': 'لم يتم العثور على أغانٍ',
      'no_songs_body': 'أضف ملفات موسيقى إلى هاتفك ثم اسحب للأسفل للتحديث.',
      'refresh': 'تحديث',
      'error_title': 'تعذّر قراءة المكتبة',
      'retry': 'إعادة المحاولة',
      'sort': 'ترتيب',
      'sort_title': 'الاسم',
      'sort_date': 'تاريخ الإضافة',
      'sort_artist': 'الفنان',
      'search_hint': 'ابحث عن أغنية أو فنان أو ألبوم',
      'search_start': 'اكتب للبحث في موسيقاك',
      'no_results': 'لا توجد نتائج',
      'no_favorites': 'اضغط على القلب بجانب أي أغنية لإضافتها هنا.',
      'no_recent': 'لا يوجد شيء بعد.',
      'playback_soon': 'التشغيل يضاف في المرحلة 3',
      'unknown': 'غير معروف',
      'now_playing': 'يتم التشغيل الآن',
      'nothing_playing': 'لا يوجد تشغيل حالياً',
      'volume': 'مستوى الصوت',
      'speed': 'السرعة',
      'shuffle': 'تشغيل عشوائي',
      'repeat': 'تكرار',
    },
  };

  static String tr(String key, String lang) =>
      _data[lang]?[key] ?? _data['en']![key] ?? key;

  /// Shows a localized "Unknown" for missing artist/album names.
  static String nameOrUnknown(String raw, String lang) =>
      (raw.isEmpty || raw == unknownMarker) ? tr('unknown', lang) : raw;
}
