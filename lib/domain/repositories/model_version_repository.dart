import '../entities/model_version.dart';

/// واجهة مستودع إصدارات النماذج المحلية لفصل طبقة الذكاء الاصطناعي عن تفاصيل SQLite
abstract interface class ModelVersionRepository {
  Future<List<ModelVersion>> getAllModels();
  Future<void> upsertModel(ModelVersion model);
  Future<void> setActiveModel(ModelVersion model);
}
