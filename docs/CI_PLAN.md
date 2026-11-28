# خطة التحقق عبر GitHub Actions (`CI_PLAN`) — KALAMNA | كلامنا

## 1. الغرض
تعذّر تشغيل `flutter test` محلياً داخل بيئة Termux/PRoot بسبب غياب المكتبة النظامية `libvk_swiftshader.so` عن `flutter_tester`:
- `flutter pub get`: **PASS**
- `flutter analyze`: **PASS**
- `flutter test`: **BLOCKED (Termux/PRoot)**

لذلك تم إعداد سير عمل **GitHub Actions** (`.github/workflows/flutter-test.yml`) لتشغيل التحليل الساكن وحزمة الاختبارات الكاملة (`flutter test --reporter expanded`) على بيئة `ubuntu-latest` نظيفة قبل اعتماد إغلاق Phase 0 نهائياً.

## 2. الانتقال من Pre-release إلى Flutter Stable وقيود الاعتماديات
- **السبب:** تم تعديل قيد SDK في `pubspec.yaml` من الأثر البيئي الأولي لـ Termux (`sdk: ^3.15.0-118.1.beta` pre-release) إلى:
  ```yaml
  environment:
    sdk: '>=3.4.0 <4.0.0'
    flutter: '>=3.24.0'
  ```
  لتجنب الاعتماد على قنوات `beta` / `pre-release` في CI.
- **الإصدار المستقر المعتمد في CI:** **Flutter `3.50.1`** (`channel: 'stable'`، `Dart 3.14.0`).
  - **ملاحظة تقنية مهمة حول `3.24.5`:** رغم أن قيد المشروع نفسه يسمح بـ `>=3.24.0`، فإن حزمة `material_ui: ^1.1.0` الرسمية تفرض `sdk: ^3.13.0` و`flutter: >=3.47.0`، كما تفرض `flutter_lints: ^6.0.0` (`sdk: ^3.8.0`) و`sqflite: ^2.4.6` (`flutter: >=3.44.0`) و`path_provider: ^2.1.6` (`flutter: >=3.38.0`). لذلك تم تثبيت **Flutter `3.50.1`** (أحدث `stable` رسمي في سجل إطلاقات Flutter) بدلاً من `3.24.5` حتى ينجح `flutter pub get` و`flutter test` على `channel: 'stable'` دون تعديل كود الإنتاج.
- **نوع التشغيل:** تم استرجاع التشغيل التلقائي عند `push` و`pull_request` على `main` و`master` بالإضافة إلى `workflow_dispatch`.

## 3. خطوات رفع المشروع وتشغيل CI
1. أنشئ مستودعاً جديداً فارغاً على GitHub (بدون README أو `.gitignore` لتجنب تعارض التاريخ).
2. من داخل جذر المشروع `/storage/emulated/0/Download/Kalamna.app` نفّذ:
   ```bash
   ./scripts/push_to_github.sh <github-username> <repo-name>
   ```
   *(ملاحظة: في حال لم يمنح نظام ملفات Android `/storage/emulated/0` صلاحية التنفيذ `+x` للسكربت محلياً، شغّله عبر `bash scripts/push_to_github.sh <github-username> <repo-name>`؛ علماً أن ملف Git مفهرس بصلاحية `100755`.)*
3. يبدأ تشغيل **Flutter CI** تلقائياً بمجرد الدفع على `main` عبر مشغّل `push`.

## 4. قراءة نتيجة CI والحصول على رابط التشغيل
1. افتح رابط Actions المطبوع بعد الدفع:
   `https://github.com/<github-username>/<repo-name>/actions`
2. اختر أحدث تشغيل لـ **Flutter CI** ثم ادخل إلى مهمة **Analyze & Test**.
3. تحقق من نجاح خطوات `Pub get` و`Analyze` و`Test` (`flutter test --reporter expanded`)، وانسخ رقم التشغيل (`#<id>`) ورابط التشغيل المباشر (`https://github.com/<user>/<repo>/actions/runs/<run-id>`).

## 5. تحديث تقرير Phase 0 بعد نجاح CI
بعد نجاح تشغيل GitHub Actions، حدّث [PHASE_0_REMEDIATION_REPORT.md](../PHASE_0_REMEDIATION_REPORT.md) في:
- سجل الاختبارات إلى: `flutter test: PASS (CI run #<id> — <url>)`
- وحالة الجاهزية إلى: `Ready for Phase 1: YES` و`Phase 0 Status: CLOSED`.
