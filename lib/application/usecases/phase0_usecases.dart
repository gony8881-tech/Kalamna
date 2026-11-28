import '../../domain/entities/dictionary_entry.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/entities/translation_record.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../../domain/repositories/translation_history_repository.dart';

/// حالة استخدام لتنفيذ ترجمة نصية عبر الموجه المحلي وحفظها عند تفعيل السجل
class TranslateTextUseCase {
  final TranslationRouter _router;
  final TranslationHistoryRepository _historyRepository;

  const TranslateTextUseCase({
    required TranslationRouter router,
    required TranslationHistoryRepository historyRepository,
  }) : this._internal(router, historyRepository);

  const TranslateTextUseCase._internal(
    this._router,
    this._historyRepository,
  );

  Future<String> call({
    required String text,
    required TranslationDirection direction,
    bool saveToHistory = true,
  }) async {
    final translated = await _router.routeTextTranslation(
      text: text,
      direction: direction,
    );

    if (saveToHistory) {
      await _historyRepository.saveTranslation(
        TranslationRecord(
          sourceText: text,
          translatedText: translated,
          sourceLang: direction.source.code,
          targetLang: direction.target.code,
          inputMode: 'text',
          createdAt: DateTime.now(),
        ),
      );
    }
    return translated;
  }
}

/// حالة استخدام للبحث في القاموس السوداني المحلي
class SearchSudaneseDictionaryUseCase {
  final DictionaryRepository _dictionaryRepository;

  const SearchSudaneseDictionaryUseCase(this._dictionaryRepository);

  Future<List<DictionaryEntry>> call(String query) {
    if (query.trim().isEmpty) {
      return _dictionaryRepository.getAllTerms();
    }
    return _dictionaryRepository.searchTerms(query);
  }
}
