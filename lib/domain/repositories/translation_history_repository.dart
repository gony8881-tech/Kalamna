import '../entities/translation_record.dart';

abstract interface class TranslationHistoryRepository {
  Future<int> saveTranslation(TranslationRecord record);
  Future<List<TranslationRecord>> getRecentTranslations({int limit = 50});
  Future<void> toggleFavorite(int id, bool isFavorite);
  Future<void> deleteTranslation(int id);
  Future<void> clearAllTranslations();
}
