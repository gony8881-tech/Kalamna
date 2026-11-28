import '../../core/errors/app_failures.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';

/// موجه الترجمة المحلي الذي يتحقق من صحة الاتجاه ويمرر النص عبر NLP ثم المحرك القابل للاستبدال
class OfflineTranslationRouter implements TranslationRouter {
  final TranslationEngine _translationEngine;
  final NlpEngine? _nlpEngine;

  const OfflineTranslationRouter(
    TranslationEngine translationEngine, {
    NlpEngine? nlpEngine,
  }) : this._withNlp(translationEngine, nlpEngine);

  const OfflineTranslationRouter._withNlp(
    this._translationEngine,
    this._nlpEngine,
  );

  @override
  Future<String> routeTextTranslation({
    required String text,
    required TranslationDirection direction,
  }) async {
    if (!direction.isValid) {
      throw const AppFailure(
        code: 'INVALID_DIRECTION',
        message: 'Source and target languages must differ.',
      );
    }

    if (!_translationEngine.isLoaded) {
      throw const NotImplementedInPhase0Failure('Offline translation routing');
    }

    var preparedText = text;
    if (direction.source == SupportedLanguage.sudaneseArabic &&
        _nlpEngine != null &&
        _nlpEngine.isLoaded) {
      preparedText = await _nlpEngine.normalizeSudaneseText(text);
    }

    return _translationEngine.translate(
      text: preparedText,
      direction: direction,
    );
  }
}
