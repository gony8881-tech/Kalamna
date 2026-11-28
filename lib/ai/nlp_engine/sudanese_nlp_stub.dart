import '../../core/errors/app_failures.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';

/// هيكل أولي لمحرك المعالجة اللغوية للهجة السودانية (Phase 0 Stub)
class SudaneseNlpEngineStub implements NlpEngine {
  @override
  bool get isLoaded => false;

  @override
  Future<void> loadModel(ModelVersion model) async {
    throw const NotImplementedInPhase0Failure('NLP normalization model loading');
  }

  @override
  Future<String> normalizeSudaneseText(String input) async {
    throw const NotImplementedInPhase0Failure('Sudanese NLP normalization');
  }

  @override
  Future<void> unload() async {}
}
