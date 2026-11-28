/// كيان سجل الترجمة المخزن محلياً في SQLite
class TranslationRecord {
  final int? id;
  final String sourceText;
  final String translatedText;
  final String sourceLang;
  final String targetLang;
  final String inputMode; // 'text' or 'voice'
  final String? audioPath;
  final String? modelVersionId;
  final double? confidenceScore;
  final bool isFavorite;
  final DateTime createdAt;

  const TranslationRecord({
    this.id,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLang,
    required this.targetLang,
    required this.inputMode,
    this.audioPath,
    this.modelVersionId,
    this.confidenceScore,
    this.isFavorite = false,
    required this.createdAt,
  });
}
