/// واجهة مجردة لمحرك الترجمة تتيح حقن الاعتمادية واستبدال المحرك (Stub / ONNX) دون تغيير الواجهة
abstract class TranslationEngine {
  Future<String> translate(
    String text,
    String sourceLang,
    String targetLang,
  );
}
