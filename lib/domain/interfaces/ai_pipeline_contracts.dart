import 'dart:typed_data';

import '../entities/model_version.dart';
import '../entities/supported_language.dart';

/// عقود محركات الذكاء الاصطناعي المحلية لضمان استبدال النماذج دون تغيير المنطق أو الواجهة
abstract interface class AudioProcessor {
  Future<Float32List> normalizePcm16KhzFromFile(String audioFilePath);
  Future<Int16List> convertToPcm16(Uint8List rawAudioBytes);
}

abstract interface class AsrEngine {
  bool get isLoaded;
  String get engineId;
  Future<void> loadModel(ModelVersion model);
  Future<String> transcribePcm(
    Float32List pcm16Khz, {
    required SupportedLanguage languageHint,
  });
  Future<String> transcribeFile(
    String audioFilePath, {
    required SupportedLanguage languageHint,
  });
  Future<void> unload();
}

abstract interface class TranslationEngine {
  bool get isLoaded;
  String get engineId;
  Future<void> loadModel(ModelVersion model);
  Future<String> translate({
    required String text,
    required TranslationDirection direction,
  });
  Stream<String> translateStream({
    required String text,
    required TranslationDirection direction,
  });
  Future<void> cancel();
  Future<void> unload();
}

abstract interface class NlpEngine {
  bool get isLoaded;
  Future<void> loadModel(ModelVersion model);
  Future<String> normalizeSudaneseText(String input);
  Future<void> unload();
}

abstract interface class TranslationRouter {
  Future<String> routeTextTranslation({
    required String text,
    required TranslationDirection direction,
  });
}

abstract interface class ModelManagerContract {
  Future<List<ModelVersion>> listInstalledModels();
  Future<bool> verifyModelIntegrity(ModelVersion model);
  Future<bool> checkDeviceCompatibility(ModelVersion model);
  Future<void> loadModel(ModelVersion model);
  Future<void> replaceModel({
    required ModelVersion currentModel,
    required ModelVersion newModel,
  });
  Future<void> releaseMemory();
}
