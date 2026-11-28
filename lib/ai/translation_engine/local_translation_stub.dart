import '../../core/errors/app_failures.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';

/// هيكل أولي لمحرك الترجمة المحلي (Phase 0 Stub — سيتم دمجه في Phase 3)
class LocalTranslationEngineStub implements TranslationEngine {
  @override
  bool get isLoaded => false;

  @override
  String get engineId => 'local_translation_stub_phase0';

  @override
  Future<void> loadModel(ModelVersion model) async {
    throw const NotImplementedInPhase0Failure('Local translation model loading');
  }

  @override
  Future<String> translate({
    required String text,
    required TranslationDirection direction,
  }) async {
    throw const NotImplementedInPhase0Failure('Offline translation inference');
  }

  @override
  Stream<String> translateStream({
    required String text,
    required TranslationDirection direction,
  }) async* {
    throw const NotImplementedInPhase0Failure(
      'Offline streaming translation inference',
    );
  }

  @override
  Future<void> cancel() async {}

  @override
  Future<void> unload() async {}
}
