/// كيان مساهمة بيانات التدريب المحلية — لا يُنشأ ولا يُصدَّر دون موافقة صريحة
class DatasetContribution {
  final int? id;
  final String sourceLang;
  final String targetLang;
  final String? audioFilePath;
  final String transcriptText;
  final String translatedText;
  final bool consentGranted;
  final String? consentTimestamp;
  final bool exported;
  final DateTime createdAt;

  const DatasetContribution({
    this.id,
    required this.sourceLang,
    required this.targetLang,
    this.audioFilePath,
    required this.transcriptText,
    required this.translatedText,
    required this.consentGranted,
    this.consentTimestamp,
    this.exported = false,
    required this.createdAt,
  });
}
