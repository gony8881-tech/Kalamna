import 'translation_engine.dart';

/// محرك ترجمة وهمي مؤقت (Stub) يحاكي زمن التنفيذ قبل دمج نموذج ONNX الفعلي
class StubTranslationEngine implements TranslationEngine {
  final Duration simulatedDelay;
  final String stubResponse;

  const StubTranslationEngine({
    this.simulatedDelay = const Duration(milliseconds: 250),
    this.stubResponse = 'Translation Engine will be integrated here',
  });

  @override
  Future<String> translate(
    String text,
    String sourceLang,
    String targetLang,
  ) async {
    await Future<void>.delayed(simulatedDelay);
    return stubResponse;
  }
}
