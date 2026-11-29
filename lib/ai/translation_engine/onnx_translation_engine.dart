import 'dart:io';

import 'translation_engine.dart';

/// محرك ترجمة ONNX المحلي: يتحقق من توفر ملف النموذج على الجهاز تمهيداً لربط FFI في المرحلة 3
class OnnxTranslationEngine implements TranslationEngine {
  final String modelFilePath;

  const OnnxTranslationEngine({
    required this.modelFilePath,
  });

  @override
  Future<String> translate(
    String text,
    String sourceLang,
    String targetLang,
  ) async {
    final hasPath = modelFilePath.trim().isNotEmpty;
    final exists = hasPath && await File(modelFilePath).exists();
    if (!exists) {
      return 'Sudanese ONNX model is not downloaded yet ($modelFilePath)';
    }
    return 'Sudanese ONNX model loaded ($modelFilePath) — runtime integration pending';
  }
}
