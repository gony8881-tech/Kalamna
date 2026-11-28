import 'dart:typed_data';

import '../../core/errors/app_failures.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';

/// هيكل أولي لمحرك التعرف على الكلام Whisper / whisper.cpp (Phase 0 Stub)
class WhisperAsrEngineStub implements AsrEngine {
  @override
  bool get isLoaded => false;

  @override
  String get engineId => 'whisper_cpp_stub_phase0';

  @override
  Future<void> loadModel(ModelVersion model) async {
    throw const NotImplementedInPhase0Failure('Whisper ASR model loading');
  }

  @override
  Future<String> transcribePcm(
    Float32List pcm16Khz, {
    required SupportedLanguage languageHint,
  }) async {
    throw const NotImplementedInPhase0Failure('Offline ASR PCM transcription');
  }

  @override
  Future<String> transcribeFile(
    String audioFilePath, {
    required SupportedLanguage languageHint,
  }) async {
    throw const NotImplementedInPhase0Failure('Offline ASR file transcription');
  }

  @override
  Future<void> unload() async {}
}
