/// Strings used by the settings screen (English + Arabic).
class SettingsStrings {
  SettingsStrings._();

  static const Map<String, Map<String, String>> _data = {
    'en': {
      'settings': 'Settings',
      'section_appearance': 'Appearance',
      'section_library': 'Library',
      'section_permissions': 'Permissions',
      'section_lockscreen': 'Lock screen & notifications',
      'section_about': 'About',
      'rescan': 'Rescan music library',
      'rescan_done': 'Library updated. Songs found',
      'music_access': 'Music access',
      'notif_access': 'Notifications',
      'granted': 'Allowed',
      'not_granted': 'Not allowed',
      'open_app_settings': 'Open app settings',
      'open_app_settings_sub': 'Notifications, battery and permissions',
      'lockscreen_help':
          'To show the player on the lock screen: allow notifications for SONARA, and in your phone settings allow notifications on the lock screen. On some phones (Xiaomi, Huawei, Oppo, Samsung) also set SONARA battery usage to "No restrictions" so playback is not stopped in the background.',
      'about_desc': 'Offline music player with a vinyl design.',
      'version': 'Version',
    },
    'ar': {
      'settings': 'الإعدادات',
      'section_appearance': 'المظهر',
      'section_library': 'المكتبة',
      'section_permissions': 'الأذونات',
      'section_lockscreen': 'شاشة القفل والإشعارات',
      'section_about': 'حول التطبيق',
      'rescan': 'إعادة فحص مكتبة الموسيقى',
      'rescan_done': 'تم تحديث المكتبة. عدد الأغاني',
      'music_access': 'الوصول للموسيقى',
      'notif_access': 'الإشعارات',
      'granted': 'مسموح',
      'not_granted': 'غير مسموح',
      'open_app_settings': 'فتح إعدادات التطبيق',
      'open_app_settings_sub': 'الإشعارات والبطارية والأذونات',
      'lockscreen_help':
          'لعرض المشغل على شاشة القفل: اسمح بالإشعارات لتطبيق SONARA، ومن إعدادات هاتفك اسمح بظهور الإشعارات على شاشة القفل. وفي بعض الهواتف (شاومي، هواوي، أوبو، سامسونج) اضبط استهلاك البطارية لـ SONARA على "بدون قيود" حتى لا يتوقف التشغيل في الخلفية.',
      'about_desc': 'مشغل موسيقى بدون إنترنت بتصميم أسطوانات.',
      'version': 'الإصدار',
    },
  };

  static Set<String> keys(String lang) =>
      (_data[lang] ?? const <String, String>{}).keys.toSet();

  static String tr(String key, String lang) =>
      _data[lang]?[key] ?? _data['en']![key] ?? key;
}
