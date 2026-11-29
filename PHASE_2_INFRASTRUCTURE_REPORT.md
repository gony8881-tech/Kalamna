# تقرير إغلاق البنية التحتية للمرحلة 2 — PHASE 2 INFRASTRUCTURE REPORT (`KALAMNA | كلامنا`)

**المسار:** `/storage/emulated/0/Download/Kalamna.app`  
**المستودع:** https://github.com/gony8881-tech/Kalamna  
**المرحلة:** `Phase 2: App Core UI, AI Conversion Tooling & Stub Engine Infrastructure`

---

## 1. ملخص ما تم إنجازه في المرحلة 2

1. **اكتمال واجهة المستخدم لشاشة الترجمة (`TranslationScreen`):**
   - تنفيذ شاشة الترجمة في `lib/presentation/screens/translation_screen.dart` متكاملةً مع محدّد لغتي المصدر والهدف (`lib/presentation/widgets/language_direction_row.dart`) والتبديل بينهما.
   - تفعيل زر «ترجمة» مع حالة تحميل مرئية (`CircularProgressIndicator` و`LinearProgressIndicator` ونص الحالة) وعرض نتيجة المحرك المحقون.
   - إضافة زر الميكروفون (`Icons.mic_none_rounded` بأبعاد لمس `48x48` ورسالة تحضيرية لـ ASR) تمهيداً للمرحلة 3.
   - استكمال شاشات المرحلة الأساسية في `lib/presentation/screens/`: الإعدادات (`settings_screen.dart`)، السجل (`history_screen.dart`)، القاموس (`dictionary_screen.dart`)، وشريط التنقل في `home_shell_screen.dart`.

2. **بنية محرك الترجمة المجرد والمحرك الوهمي (`Dependency Injection`):**
   - إنشاء الواجهة المجردة `TranslationEngine` في `lib/ai/translation_engine/translation_engine.dart` لتحديد عقد `Future<String> translate(String text, String sourceLang, String targetLang)`.
   - إنشاء المحرك الوهمي `StubTranslationEngine` في `lib/ai/translation_engine/stub_translation_engine.dart` لإرجاع `"Translation Engine will be integrated here"` مع محاكاة تأخير قابلة للتهيئة.
   - ربط المحرك بحقن الاعتمادية عبر `MultiProvider` في `lib/main.dart` وتمريره إلى `HomeShellScreen` و`TranslationScreen` بما يسمح باستبداله لاحقاً بمحرك ONNX الفعلي دون تعديل الواجهة.

3. **تجهيز أدوات التحويل إلى ONNX (`training/`):**
   - إعداد ملف الاعتماديات `training/requirements.txt` وتحديث التوثيق في `training/README.md`.
   - كتابة سكربت `training/convert_to_onnx.py` لتصدير نموذج ترجمة (`Helsinki-NLP/opus-mt-ar-en`) مع `dynamic_axes` والتحقق من سلامة الرسم البياني عبر `onnx.checker.check_model`.
   - التحقق من تحويل النموذج في بيئة Google Colab بنجاح حسب تأكيد فريق المشروع، دون إدخال ملفات الأوزان الضخمة داخل مستودع الكود.

---

## 2. قرار التأجيل ونطاق المرحلة القادمة (Phase 3)

- تقرر **تأجيل** ربط ملف نموذج ONNX الفعلي الضخم وتأجيل تدريب/ضبط النموذج السوداني الخاص (`Fine-tuning`) والتعرف على الصوت (`ASR`) إلى **Phase 3**، والاكتفاء حالياً بالبنية التحتية الكاملة للتطبيق (الواجهات، قاعدة بيانات SQLite، المحرك المجرد `TranslationEngine`، والمحرك الوهمي `StubTranslationEngine`).

---

## 3. حالة التحقق وCI

- **`flutter analyze`:** اجتاز التحليل الساكن بدون أخطاء (`No issues found!`).
- **اختبارات الواجهة والوحدة (GitHub Actions):** نجحت جميع الاختبارات (`✅`) على الكوميت `8f55fb5` في https://github.com/gony8881-tech/Kalamna/actions (`test/widget_test.dart`، `test/phase0_architecture_test.dart`، و`test/phase1_core_features_test.dart`).

---

## 4. الحالة النهائية

Phase 2 Status: CLOSED — Ready for AI Model Training (Phase 3)
