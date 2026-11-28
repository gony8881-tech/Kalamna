import 'dart:ui' show Locale, TextDirection;

/// نظام توطين خفيف يدعم العربية (RTL) والإنجليزية (LTR) دون أي اعتماد على حزم الواجهة
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';
  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String get appTitle => isArabic ? 'كلامنا | KALAMNA' : 'KALAMNA | كلامنا';
  String get slogan =>
      isArabic ? 'كلامنا.. لغتنا تجمعنا.' : 'KALAMNA.. Our language unites us.';
  String get emblemSemanticsLabel => isArabic
      ? 'شعار كلامنا المستوحى من علم السودان'
      : 'KALAMNA emblem inspired by the Sudanese flag';
  String get phaseBanner => isArabic
      ? 'المرحلة 0: تأسيس المشروع (لم يتم دمج نماذج الذكاء الاصطناعي بعد)'
      : 'Phase 0: Project Foundation (Offline AI models not integrated yet)';
  String get sourceLanguageLabel => isArabic ? 'لغة المصدر' : 'Source Language';
  String get targetLanguageLabel => isArabic ? 'لغة الهدف' : 'Target Language';
  String get swapLanguages => isArabic ? 'تبديل اللغتين' : 'Swap languages';
  String get supportedDirectionsTitle => isArabic
      ? 'اتجاهات الترجمة المعتمدة (6 مسارات)'
      : 'Supported Translation Directions (6 Paths)';
  String get modulesOverviewTitle => isArabic
      ? 'وحدات النظام الجاهزة للربط (6 جداول SQLite)'
      : 'Core System Modules Ready for Phase 1+ (6 SQLite Tables)';
  String get voiceModeTitle => isArabic ? 'الترجمة الصوتية' : 'Voice Translation';
  String get textModeTitle => isArabic ? 'الترجمة النصية' : 'Text Translation';
  String get historyTitle => isArabic ? 'سجل الترجمات' : 'Translation History';
  String get dictionaryTitle =>
      isArabic ? 'قاموس التعبيرات السودانية' : 'Sudanese Dictionary';
  String get correctionsTitle => isArabic ? 'تصحيح الترجمات' : 'Corrections';
  String get settingsTitle => isArabic ? 'إعدادات المستخدم' : 'User Settings';
  String get datasetTitle =>
      isArabic ? 'جمع البيانات (بموافقة صريحة)' : 'Dataset Collection (Opt-In)';
  String get modelManagerTitle =>
      isArabic ? 'إدارة النماذج المحلية' : 'Local Model Manager';
  String get offlineBadge =>
      isArabic ? 'محلي بالكامل • Offline First' : '100% Local • Offline First';
  String get switchLocaleButton => isArabic ? 'English' : 'العربية';
  String get toggleThemeTooltip => isArabic ? 'تبديل المظهر' : 'Toggle theme';
  String get retryLabel => isArabic ? 'إعادة المحاولة' : 'Retry';
  String get phase0StubNotice => isArabic
      ? 'الترجمة الفعلية غير مفعّلة في Phase 0 — البنية المعمارية وقاعدة البيانات مهيأة للمرحلة القادمة.'
      : 'Live translation is disabled in Phase 0 — architecture and SQLite schema are ready for Phase 1.';

  String historySubtitle() => isArabic
      ? 'محفوظ محلياً في جدول translations'
      : 'Stored locally in translations table';

  String dictionarySubtitle(int count) => isArabic
      ? 'محفوظ محلياً في جدول dictionary ($count عبارة)'
      : 'Stored locally in dictionary table ($count entries)';

  String correctionsSubtitle() => isArabic
      ? 'مرتبط بجدول corrections'
      : 'Linked to corrections table';

  String settingsSubtitle() => isArabic
      ? 'تفضيلات محلية في جدول user_settings'
      : 'Local preferences in user_settings table';

  String datasetSubtitle() => isArabic
      ? 'بموافقة صريحة فقط في جدول dataset_contributions'
      : 'Opt-in only in dataset_contributions table';

  String modelManagerSubtitle(int count) => isArabic
      ? 'سجل النماذج في جدول model_versions ($count)'
      : 'Registry in model_versions table ($count)';

  String languageName(String code) {
    return switch (code) {
      'ar-SD' => isArabic ? 'العربية السودانية' : 'Sudanese Arabic',
      'ar' => isArabic ? 'العربية الفصحى' : 'Modern Standard Arabic',
      'en' => isArabic ? 'الإنجليزية' : 'English',
      _ => code,
    };
  }
}
