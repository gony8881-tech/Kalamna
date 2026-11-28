import '../entities/dictionary_entry.dart';

abstract interface class DictionaryRepository {
  Future<void> seedFromAssetsIfEmpty();
  Future<List<DictionaryEntry>> searchTerms(String query);
  Future<List<DictionaryEntry>> getAllTerms();
  Future<int> addEntry(DictionaryEntry entry);
}
