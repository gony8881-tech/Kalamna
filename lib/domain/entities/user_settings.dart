/// كيان إعدادات المستخدم المحلية
class UserSettings {
  final String appLocale; // 'ar' or 'en'
  final String defaultSourceLang;
  final String defaultTargetLang;
  final String themeMode; // 'light' | 'dark' | 'system'
  final bool allowDatasetCollection; // false by default (opt-in only)
  final bool autoSaveHistory;
  final DateTime updatedAt;

  const UserSettings({
    this.appLocale = 'ar',
    this.defaultSourceLang = 'ar-SD',
    this.defaultTargetLang = 'en',
    this.themeMode = 'system',
    this.allowDatasetCollection = false,
    this.autoSaveHistory = true,
    required this.updatedAt,
  });
}
