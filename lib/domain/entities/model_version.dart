/// نوع النموذج المحلي داخل بنية الذكاء الاصطناعي
enum LocalModelType { asr, translation, nlp }

/// كيان يصف نسخة نموذج محلي وحالة توافقه وسلامته
class ModelVersion {
  final int? id;
  final String modelKey;
  final LocalModelType modelType;
  final String version;
  final String filePath;
  final String expectedSha256;
  final int fileSizeBytes;
  final int minRamMb;
  final bool isActive;
  final bool isVerified;
  final DateTime installedAt;

  const ModelVersion({
    this.id,
    required this.modelKey,
    required this.modelType,
    required this.version,
    required this.filePath,
    required this.expectedSha256,
    required this.fileSizeBytes,
    required this.minRamMb,
    this.isActive = false,
    this.isVerified = false,
    required this.installedAt,
  });
}
