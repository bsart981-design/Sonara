/// Strings for equalizer, sleep timer and themes (English + Arabic).
class FeatureStrings {
  FeatureStrings._();

  static const Map<String, Map<String, String>> _data = {
    'en': {
      'section_playback': 'Playback',
      'equalizer': 'Equalizer',
      'eq_on': 'Equalizer enabled',
      'eq_unavailable':
          'The equalizer is available once a song has been loaded. Play any song, then come back and tap "Try again".',
      'eq_failed':
          'If it still does not appear, this device or player may not support audio effects.',
      'eq_retry': 'Try again',
      'eq_presets': 'Presets',
      'eq_bands': 'Frequency bands',
      'eq_bass': 'Bass boost',
      'eq_treble': 'Treble',
      'eq_reset': 'Reset',
      'eq_normal': 'Normal',
      'eq_rock': 'Rock',
      'eq_pop': 'Pop',
      'eq_jazz': 'Jazz',
      'eq_classical': 'Classical',
      'eq_custom': 'Custom',
      'sleep_timer': 'Sleep timer',
      'sleep_active': 'Music will stop in',
      'sleep_at_song_end': 'Stops when this song ends',
      'sleep_end_of_song': 'End of current song',
      'sleep_cancel': 'Cancel timer',
      'sleep_min': 'minutes',
      'sleep_need_playing': 'Start playing a song to set the timer.',
      'sleep_set': 'Sleep timer set',
      'sleep_hint':
          'The volume fades out smoothly before the music stops. The timer works while the app is in the background, but it may be cancelled if you close the app from the recent apps list.',
      'themes_hint': 'Swipe to browse the themes, then tap Apply',
      'apply_theme': 'Apply theme',
      'current_theme': 'Current theme',
      'dynamic_bg': 'Background from the album cover',
      'dynamic_bg_sub': 'The player background follows the cover colors',
      'style_vinyl': 'Classic vinyl',
      'style_turntable': 'Close-up turntable',
      'style_arc': 'Arc',
      'style_wave': 'Wave',
      'style_oval': 'Oval',
      'style_dial': 'Jog dial',
    },
    'ar': {
      'section_playback': 'التشغيل',
      'equalizer': 'المعادل الصوتي',
      'eq_on': 'تفعيل المعادل',
      'eq_unavailable':
          'يصبح المعادل متاحاً بعد تحميل أغنية. شغّل أي أغنية ثم ارجع واضغط "إعادة المحاولة".',
      'eq_failed':
          'لو لم يظهر بعد ذلك، فقد لا يدعم جهازك أو المشغل المؤثرات الصوتية.',
      'eq_retry': 'إعادة المحاولة',
      'eq_presets': 'القوالب الجاهزة',
      'eq_bands': 'نطاقات التردد',
      'eq_bass': 'تعزيز الجهير',
      'eq_treble': 'الترددات العالية',
      'eq_reset': 'إعادة ضبط',
      'eq_normal': 'عادي',
      'eq_rock': 'روك',
      'eq_pop': 'بوب',
      'eq_jazz': 'جاز',
      'eq_classical': 'كلاسيك',
      'eq_custom': 'مخصص',
      'sleep_timer': 'مؤقت النوم',
      'sleep_active': 'سيتوقف التشغيل بعد',
      'sleep_at_song_end': 'سيتوقف التشغيل عند نهاية هذه الأغنية',
      'sleep_end_of_song': 'نهاية الأغنية الحالية',
      'sleep_cancel': 'إلغاء المؤقت',
      'sleep_min': 'دقيقة',
      'sleep_need_playing': 'شغّل أغنية أولاً لتفعيل المؤقت.',
      'sleep_set': 'تم ضبط مؤقت النوم',
      'sleep_hint':
          'يخفت الصوت تدريجياً قبل التوقف. يعمل المؤقت والتطبيق في الخلفية، لكنه قد يلغى لو أغلقت التطبيق من قائمة التطبيقات الأخيرة.',
      'themes_hint': 'اسحب لاستعراض الثيمات ثم اضغط تطبيق',
      'apply_theme': 'تطبيق الثيم',
      'current_theme': 'الثيم الحالي',
      'dynamic_bg': 'خلفية من غلاف الأغنية',
      'dynamic_bg_sub': 'تتغير خلفية المشغل حسب ألوان الغلاف',
      'style_vinyl': 'أسطوانة كلاسيكية',
      'style_turntable': 'مشغل أسطوانات قريب',
      'style_arc': 'قوس',
      'style_wave': 'موجة',
      'style_oval': 'بيضاوي',
      'style_dial': 'قرص دوّار',
    },
  };

  static Set<String> keys(String lang) =>
      (_data[lang] ?? const <String, String>{}).keys.toSet();

  static String tr(String key, String lang) =>
      _data[lang]?[key] ?? _data['en']![key] ?? key;
}
