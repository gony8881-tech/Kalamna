# خطة التحقق عبر GitHub Actions (`CI_PLAN`) — KALAMNA | كلامنا

## 1. الغرض
تعذّر تشغيل `flutter test` محلياً داخل بيئة Termux/PRoot بسبب غياب المكتبة النظامية `libvk_swiftshader.so` عن `flutter_tester`:
- `flutter pub get`: **PASS**
- `flutter analyze`: **PASS**
- `flutter test`: **BLOCKED (Termux/PRoot)**

لذلك تم إعداد سير عمل **GitHub Actions** (`.github/workflows/flutter-test.yml`) لتشغيل التحليل الساكن وحزمة الاختبارات الكاملة (`flutter test --reporter expanded`) على بيئة `ubuntu-latest` نظيفة قبل اعتماد إغلاق Phase 0 نهائياً.

## 2. إصدار Flutter وDart المستخدم في CI وقيد `pubspec.yaml`
- **قيد البيئة في `pubspec.yaml`:** `sdk: ^3.15.0-118.1.beta` (يفرض Dart 3.15+ ولا يسمح بالرجوع إلى Dart 3.4.x / Flutter `3.24.5` دون إعادة كتابة الاعتماديات مثل `material_ui: ^1.1.0`).
- **Flutter:** `3.51.0-0.2.pre`
- **Dart:** `3.15.0-118.1.beta` (`3.15.0 (build 3.15.0-118.1.beta)`)
- **نوع التشغيل المؤقت:** تم الاكتفاء بـ `workflow_dispatch` مؤقتاً (مع خطوة `Manual dispatch only (temp)` وإزالة مشغّلات `push`/`pull_request` مؤقتاً) لتجربة تشغيل هذا الإصدار يدوياً بعد الدفع قبل تفعيل التشغيل التلقائي.
- **ملاحظة إعداد `subosito/flutter-action@v2`:** رغم أن أداة Flutter المحلية في Termux تطبع `channel stable`، فإن مستودع إطلاقات Flutter الرسمي (`releases_linux.json`) يدرج `3.51.0-0.2.pre` تحت قناة **`beta`**. لذلك ضُبط الـ workflow على `flutter-version: '3.51.0-0.2.pre'` مع `channel: 'beta'` لضمان نجاح التثبيت على GitHub Actions.

## 3. خطوات رفع المشروع وتشغيل CI يدوياً
1. أنشئ مستودعاً جديداً فارغاً على GitHub (بدون README أو `.gitignore` لتجنب تعارض التاريخ).
2. من داخل جذر المشروع `/storage/emulated/0/Download/Kalamna.app` نفّذ:
   ```bash
   ./scripts/push_to_github.sh <github-username> <repo-name>
   ```
   *(ملاحظة: في حال لم يمنح نظام ملفات Android `/storage/emulated/0` صلاحية التنفيذ `+x` للسكربت محلياً، شغّله عبر `bash scripts/push_to_github.sh <github-username> <repo-name>`؛ علماً أن ملف Git مفهرس بصلاحية `100755`.)*
3. افتح تبويب **Actions** ثم اختر **Flutter CI** واضغط **Run workflow** (تشغيل يدوي عبر `workflow_dispatch`) لتجربة الإصدار `3.51.0-0.2.pre`.

## 4. قراءة نتيجة CI والحصول على رابط التشغيل
1. افتح رابط Actions المطبوع بعد الدفع:
   `https://github.com/<github-username>/<repo-name>/actions`
2. اختر أحدث تشغيل لـ **Flutter CI** ثم ادخل إلى مهمة **Analyze & Test**.
3. تحقق من نجاح خطوات `Pub get` و`Analyze` و`Test` (`flutter test --reporter expanded`)، وانسخ رقم التشغيل (`#<id>`) ورابط التشغيل المباشر (`https://github.com/<user>/<repo>/actions/runs/<run-id>`).

## 5. تحديث تقرير Phase 0 بعد نجاح CI
بعد نجاح تشغيل GitHub Actions، حدّث [PHASE_0_REMEDIATION_REPORT.md](../PHASE_0_REMEDIATION_REPORT.md) في:
- سجل الاختبارات إلى: `flutter test: PASS (CI run #<id> — <url>)`
- وحالة الجاهزية إلى: `Ready for Phase 1: YES` و`Phase 0 Status: CLOSED`.
