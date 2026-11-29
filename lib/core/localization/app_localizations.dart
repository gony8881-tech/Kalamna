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
      ? 'المرحلة 1: الوظائف الأساسية (بدون نماذج الذكاء الاصطناعي بعد)'
      : 'Phase 1: Core Features (AI models not integrated yet)';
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
      ? 'الترجمة الفعلية غير مفعّلة بعد — البنية المعمارية وقاعدة البيانات جاهزتان لربط النماذج.'
      : 'Live translation is not enabled yet — architecture and SQLite schema are ready for model integration.';

  // التنقل الرئيسي (Phase 1)
  String get navHome => isArabic ? 'الرئيسية' : 'Home';
  String get navTranslate => isArabic ? 'الترجمة' : 'Translate';
  String get navDictionary => isArabic ? 'القاموس' : 'Dictionary';
  String get navHistory => isArabic ? 'السجل' : 'History';
  String get navSettings => isArabic ? 'الإعدادات' : 'Settings';

  // شاشة الإعدادات
  String get settingsScreenSubtitle => isArabic
      ? 'تحفظ التفضيلات محلياً في جدول user_settings'
      : 'Preferences are stored locally in user_settings';
  String get appLanguageTitle => isArabic ? 'لغة التطبيق' : 'App Language';
  String get appLanguageArabic => isArabic ? 'العربية (RTL)' : 'Arabic (RTL)';
  String get appLanguageEnglish =>
      isArabic ? 'الإنجليزية (LTR)' : 'English (LTR)';
  String get appearanceTitle => isArabic ? 'مظهر التطبيق' : 'Appearance';
  String get themeLight => isArabic ? 'الوضع الفاتح' : 'Light';
  String get themeDark => isArabic ? 'الوضع الداكن' : 'Dark';
  String get themeSystem => isArabic ? 'تلقائي (النظام)' : 'System';
  String get preferencesTitle =>
      isArabic ? 'تفضيلات السجل والبيانات' : 'History & Data Preferences';
  String get autoSaveHistoryTitle =>
      isArabic ? 'حفظ سجل الترجمات تلقائياً' : 'Auto-save translation history';
  String get autoSaveHistorySubtitle => isArabic
      ? 'تخزين الترجمات محلياً في جدول translations'
      : 'Store translations locally in the translations table';
  String get allowDatasetTitle => isArabic
      ? 'السماح بجمع بيانات التدريب'
      : 'Allow training dataset collection';
  String get allowDatasetSubtitle => isArabic
      ? 'بموافقة صريحة فقط — لا يتم إرسال أي بيانات تلقائياً'
      : 'Opt-in only — no data is uploaded automatically';

  // شاشة سجل الترجمات
  String get historyScreenSubtitle => isArabic
      ? 'البيانات المقروءة محلياً من جدول translations'
      : 'Loaded locally from the translations table';
  String get historyEmptyTitle =>
      isArabic ? 'سجل الترجمات فارغ حالياً' : 'Translation history is empty';
  String get historyEmptySubtitle => isArabic
      ? 'ستظهر هنا الترجمات المحفوظة في قاعدة البيانات المحلية عند تفعيل الترجمة الفعلية.'
      : 'Locally saved translations will appear here once live translation is enabled.';
  String get deleteRecordTooltip => isArabic ? 'حذف السجل' : 'Delete entry';
  String get clearAllButton => isArabic ? 'مسح الكل' : 'Clear All';
  String get clearAllDialogTitle =>
      isArabic ? 'مسح جميع السجلات' : 'Clear all history';
  String get clearAllDialogMessage => isArabic
      ? 'هل تريد حذف جميع سجلات الترجمة المحفوظة من قاعدة البيانات المحلية؟'
      : 'Delete all saved translation records from the local database?';
  String get cancelButton => isArabic ? 'إلغاء' : 'Cancel';
  String get confirmClearButton => isArabic ? 'مسح الكل' : 'Clear All';
  String get refreshHistoryTooltip =>
      isArabic ? 'تحديث السجل' : 'Refresh history';
  String get toggleFavoriteTooltip =>
      isArabic ? 'تبديل المفضلة' : 'Toggle favorite';
  String get historyClearedNotice =>
      isArabic ? 'تم مسح جميع السجلات' : 'All history cleared';
  String get historyDeletedNotice =>
      isArabic ? 'تم حذف السجل' : 'Entry deleted';

  // شاشة الترجمة (UI + Stub)
  String get translationScreenTitle =>
      isArabic ? 'الترجمة النصية' : 'Text Translation';
  String get translationScreenSubtitle => isArabic
      ? 'واجهة المرحلة 1 — بدون نماذج ذكاء اصطناعي بعد'
      : 'Phase 1 UI — offline AI models not integrated yet';
  String get translationInputLabel =>
      isArabic ? 'النص المراد ترجمته' : 'Source text';
  String get translationInputHint =>
      isArabic ? 'اكتب النص هنا...' : 'Enter text to translate...';
  String get clearInputTooltip => isArabic ? 'مسح النص' : 'Clear text';
  String get convertButtonLabel => isArabic ? 'ترجمة' : 'Translate';
  String get translatingLabel =>
      isArabic ? 'جاري الترجمة...' : 'Translating...';
  String get voiceInputTooltip =>
      isArabic ? 'الإدخال الصوتي (المرحلة 3)' : 'Voice input (Phase 3)';
  String get voiceInputPhase3Notice => isArabic
      ? 'التعرف على الصوت (ASR) قيد التحضير للمرحلة 3.'
      : 'Voice recognition (ASR) is being prepared for Phase 3.';
  String get translationOutputTitle =>
      isArabic ? 'النتيجة' : 'Translation Result';
  String get translationStubMessage => isArabic
      ? 'قيد التطوير — سيتم تفعيل الترجمة المحلية عند ربط نماذج الذكاء الاصطناعي.'
      : 'Under development — local translation will be enabled once AI models are integrated.';
  String get translationEmptyInputHint => isArabic
      ? 'أدخل نصاً أولاً ثم اضغط على زر التحويل.'
      : 'Enter some text first, then tap Convert.';
  String get translationOutputPlaceholder => isArabic
      ? 'ستظهر نتيجة الترجمة هنا بعد تفعيل المحرك المحلي.'
      : 'Translated text will appear here once the local engine is enabled.';

  // شاشة القاموس (Phase 1)
  String get dictionaryScreenSubtitle => isArabic
      ? 'المداخل المحفوظة محلياً في جدول dictionary'
      : 'Entries stored locally in the dictionary table';
  String get dictionarySearchLabel =>
      isArabic ? 'بحث في القاموس' : 'Search dictionary';
  String get dictionarySearchHint => isArabic
      ? 'ابحث بالعربية أو الإنجليزية...'
      : 'Search in Arabic or English...';
  String get dictionaryEmptyTitle =>
      isArabic ? 'لا توجد نتائج مطابقة' : 'No matching entries found';
  String get dictionaryEmptySubtitle => isArabic
      ? 'جرّب البحث بكلمة سودانية أو فصحى أو إنجليزية أخرى.'
      : 'Try another Sudanese, MSA, or English keyword.';
  String get dictionaryMsaLabel => isArabic ? 'الفصحى' : 'MSA';
  String get dictionaryEnglishLabel => isArabic ? 'الإنجليزية' : 'English';
  String get dictionaryExampleLabel => isArabic ? 'مثال' : 'Example';
  String dictionaryEntryCount(int count) =>
      isArabic ? '$count مدخل' : '$count entries';

  // اختيار محرك الترجمة الديناميكي
  String get translationEngineTitle =>
      isArabic ? 'محرك الترجمة' : 'Translation Engine';
  String get translationEngineSubtitle => isArabic
      ? 'اختر نموذج الترجمة النشط المحفوظ في جدول model_versions'
      : 'Select the active translation model saved in model_versions';
  String get translationEngineLabel =>
      isArabic ? 'النموذج النشط' : 'Active Model';
  String get modelOptionStub =>
      isArabic ? 'النموذج الافتراضي (Stub)' : 'Default Model (Stub)';
  String get modelOptionSudanese => isArabic
      ? 'النموذج السوداني (قيد التطوير)'
      : 'Sudanese Model (In Development)';
  String get modelStatusBuiltin => isArabic
      ? 'جاهز — محرك تجريبي مدمج (Stub)'
      : 'Ready — built-in Stub engine';
  String get modelStatusOnDisk => isArabic
      ? 'ملف ONNX متاح محلياً ويعمل أوفلاين'
      : 'ONNX model file found locally for offline use';
  String get modelStatusNotDownloaded => isArabic
      ? 'ملف النموذج غير منزّل بعد في مجلد models/'
      : 'Model file not downloaded yet in models/ directory';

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
