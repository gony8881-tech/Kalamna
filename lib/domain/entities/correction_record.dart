/// كيان تصحيح الترجمات المعتمد لتحسين جودة البيانات مستقبلاً
class CorrectionRecord {
  final int? id;
  final int translationId;
  final String originalTranslation;
  final String correctedTranslation;
  final String? notes;
  final bool approvedForTraining;
  final DateTime createdAt;

  const CorrectionRecord({
    this.id,
    required this.translationId,
    required this.originalTranslation,
    required this.correctedTranslation,
    this.notes,
    this.approvedForTraining = false,
    required this.createdAt,
  });
}
