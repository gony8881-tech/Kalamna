/// اللغات المدعومة في تطبيق كلامنا (كلها تعمل محلياً دون إنترنت)
enum SupportedLanguage {
  sudaneseArabic(code: 'ar-SD', labelAr: 'العربية السودانية', labelEn: 'Sudanese Arabic'),
  modernStandardArabic(code: 'ar', labelAr: 'العربية الفصحى', labelEn: 'Modern Standard Arabic'),
  english(code: 'en', labelAr: 'الإنجليزية', labelEn: 'English');

  final String code;
  final String labelAr;
  final String labelEn;

  const SupportedLanguage({
    required this.code,
    required this.labelAr,
    required this.labelEn,
  });

  static SupportedLanguage fromCode(String code) {
    return SupportedLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => SupportedLanguage.sudaneseArabic,
    );
  }
}

/// تمثيل اتجاه الترجمة مع التحقق من المسارات الستة المعتمدة
class TranslationDirection {
  final SupportedLanguage source;
  final SupportedLanguage target;

  const TranslationDirection({
    required this.source,
    required this.target,
  });

  /// الاتجاهات الستة المطلوبة في المشروع
  static const List<TranslationDirection> supportedDirections = [
    TranslationDirection(
      source: SupportedLanguage.sudaneseArabic,
      target: SupportedLanguage.english,
    ),
    TranslationDirection(
      source: SupportedLanguage.sudaneseArabic,
      target: SupportedLanguage.modernStandardArabic,
    ),
    TranslationDirection(
      source: SupportedLanguage.english,
      target: SupportedLanguage.sudaneseArabic,
    ),
    TranslationDirection(
      source: SupportedLanguage.english,
      target: SupportedLanguage.modernStandardArabic,
    ),
    TranslationDirection(
      source: SupportedLanguage.modernStandardArabic,
      target: SupportedLanguage.sudaneseArabic,
    ),
    TranslationDirection(
      source: SupportedLanguage.modernStandardArabic,
      target: SupportedLanguage.english,
    ),
  ];

  bool get isValid => source != target;

  String get pairKey => '${source.code}->${target.code}';
}
