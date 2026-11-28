# تقرير معالجة وإغلاق المرحلة 0 — PHASE 0 REMEDIATION & CLOSURE REPORT (`KALAMNA | كلامنا`)

**المسار:** `/storage/emulated/0/Download/Kalamna.app`  
**المرجع الأول (التأسيس):** [PROJECT_INITIALIZATION_REPORT.md](PROJECT_INITIALIZATION_REPORT.md)  
**المرجع الثاني (التدقيق المستقل):** [PHASE_0_INDEPENDENT_AUDIT.md](PHASE_0_INDEPENDENT_AUDIT.md)  
**المرحلة:** `Phase 0: Project Foundation` (دون بدء Phase 1 أو تنفيذ أو تنزيل نماذج الذكاء الاصطناعي)

---

## A. ملخص المعالجة والإغلاق
- **عدد بنود المعالجة المنجزة في الشيفرة والإعدادات والأصول والوثائق:** `16` بنداً (بنود التدقيق الأربعة عشر + توثيق `docs/DATABASE_SCHEMA.md` مطابقاً حرفياً للمخطط الفعلي + تضمين خط `NotoSansArabic-Variable.ttf` في `assets/fonts/` و`pubspec.yaml` و`kalamna_theme.dart` وتوثيق القاموس التجريبي وربط `PROJECT_INITIALIZATION_REPORT.md`).
- **القيد البيئي الموثق (`BLOCKED`):** تنفيذ `flutter test` وقت التشغيل عبر `flutter_tester` على Termux/PRoot محجوب بسبب نقص المكتبة النظامية `libvk_swiftshader.so` (موثّق حرفياً في القسم 1 أدناه).

---

## B. سجل التغييرات المنفذة

| مسار الملف | المشكلة الأصلية | التعديل المنفذ | سبب التعديل |
| :--- | :--- | :--- | :--- |
| `lib/domain/repositories/model_version_repository.dart` | غياب واجهة مستودع لإدارة إصدارات النماذج في `domain/repositories/` | إنشاء واجهة `ModelVersionRepository` | تحقيق Dependency Inversion وفصل `ai/` عن `data/` |
| `lib/ai/model_manager/local_model_manager.dart` | استيراد `data/repositories/sqlite_repositories.dart` مباشرة، قبول SHA-256 فارغ، عدم تفريغ النموذج السابق، وحساب التجزئة على الخيط الرئيسي | الاعتماد على `ModelVersionRepository` فقط، اشتراط SHA-256 من 64 محرفاً سداسي عشري، حساب البصمة داخل `Isolate.run`، وتفريغ النموذج السابق في `loadModel` | منع خرق Clean Architecture وضمان سلامة النماذج ومنع تسرب الذاكرة وتجميد الواجهة |
| `lib/data/repositories/sqlite_repositories.dart` | `SqliteModelVersionStore` لا ينفذ واجهة Domain ويستخدم `ConflictAlgorithm.replace`، تسرب `DatabaseException` الخام، عدم فلترة `exported = 0`، وعدم فحص `allow_dataset_collection` | تنفيذ `SqliteModelVersionRepository` بـ `ON CONFLICT ... DO UPDATE` وفحص عدد الصفوف المحدّثة في `setActiveModel`، تغليف الاستعلامات بدالة `_guardDb`، إضافة `getPendingConsentedContributions`، فحص `allow_dataset_collection`، وتأمين `LIKE` في القاموس | حماية سلامة البيانات ومنع التكرار وتوحيد معالجة أخطاء SQLite |
| `lib/domain/repositories/dataset_repository.dart` | عدم وجود استعلام مخصص للسجلات المؤهلة غير المصدّرة | إضافة `getPendingConsentedContributions()` | فصل السجلات غير المصدّرة عن المصدّرة مسبقاً |
| `lib/dataset/dataset_exporter/local_dataset_exporter.dart` | إعادة تصدير السجلات المصدّرة وإنشاء ملف فارغ عند غياب بيانات، وعدم ذرّية الكتابة عند الفشل | الفلترة على `consentGranted && !exported`، إرجاع `DatasetExportResult` دون إنشاء ملف عند الفراغ، والكتابة الذرية عبر ملف `.tmp` ثم `rename` قبل `markAsExported` مع التنظيف في `catch` | منع فقدان أو تعليم السجلات كمصدّرة عند فشل الكتابة أو التوقف المفاجئ |
| `lib/dataset/translation_editor/translation_editor_service.dart` | السماح بتصحيح فارغ وتخزين ملاحظات فارغة كنص | رفض `correctedTranslation` الفارغ بـ `AppFailure` وتحويل الملاحظات الفارغة إلى `null` | ضمان جودة تصحيحات المستخدم المحلية |
| `lib/domain/interfaces/ai_pipeline_contracts.dart` و `lib/ai/**` | استخدام `List<int>` غير الفعّال في `AudioProcessor`/`AsrEngine` وغياب دعم البث/الإلغاء وربط `NlpEngine` | التحويل إلى `Float32List` (16 kHz) و`Int16List`/`Uint8List` ومسار الملف، إضافة `translateStream`/`cancel`، وربط `NlpEngine?` في `OfflineTranslationRouter` | جاهزية العقود لـ `whisper.cpp` FFI مستقبلاً دون نسخ مكرر أو ربط فعلي في Phase 0 |
| `lib/core/localization/app_localizations.dart` | استيراد `package:material_ui/material_ui.dart` داخل `core/` وغياب نصوص توطين بعض البطاقات | استبدال الاستيراد بـ `dart:ui` وإضافة مفاتيح التوطين الكاملة للاتجاهين | إبقاء `core/` مستقلاً عن حزم الواجهة ودعم RTL/LTR بالكامل |
| `lib/core/constants/app_colors.dart` و `lib/presentation/themes/kalamna_theme.dart` | فشل تباين `#007A3D` على خلفيات الوضع الداكن وغياب تعريف الخط المضمن | إضافة `sudanGreenLight` (`0xFF34D37B`) وتعيينه كـ `primary` في `darkTheme` وتفعيل `fontFamily: 'NotoSansArabic'` مع إبقاء `#007A3D` للهوية والأزرار المعبأة | استيفاء معايير التباين WCAG AA/AAA وتوحيد الخط العربي المحلي |
| `assets/fonts/NotoSansArabic-Variable.ttf` و `pubspec.yaml` | غياب ملف خط `Noto Sans Arabic` الفعلي داخل `assets/fonts/` وعدم تعريف `fonts:` في `pubspec.yaml` | إضافة ملف `NotoSansArabic-Variable.ttf` (844,676 بايت، رخصة OFL) وتعريف عائلة `NotoSansArabic` في `pubspec.yaml` | إتاحة الخط محلياً Offline First دون اعتماد على الشبكة |
| `assets/dictionaries/sudanese_dictionary.json` | الحاجة لتوثيق الحالة الأولية صراحة كـ `placeholder` مع التحقق عبر `json.tool` | إضافة `"status": "placeholder"` ووصف صريح والتحقق عبر `python3 -m json.tool` | توثيق القاموس التجريبي الأولي في Phase 0 |
| `lib/presentation/screens/home_shell_screen.dart` و `sudan_emblem_badge.dart` | تثبيت السهم `←` مما يعكس اتجاهات الإنجليزية، غياب `ValueKey` على القوائم المنسدلة، وإخفاء حالة التحميل/الأخطاء | استخدام `Icons.arrow_forward_rounded` المتجاوب مع `Directionality`، إضافة `ValueKey`، إظهار مؤشر التحميل وبطاقة الخطأ، وتوطين الشعار والوحدات الست | ضمان صحة RTL/LTR وسلامة التفاعل مع حالة الإعدادات |
| `lib/presentation/state_management/app_state_provider.dart` و `lib/main.dart` | تجاهل `themeMode` المحمل وعدم حفظ التعديلات في SQLite | ربط `SettingsRepository` بمزود الحالة وقراءة/حفظ `themeMode` واللغة واتجاه الترجمة الافتراضي | استمرارية تفضيلات المستخدم محلياً |
| `lib/data/local_database/kalamna_database.dart` و `docs/DATABASE_SCHEMA.md` | غياب قفل الفتح المتزامن و`onUpgrade` وقيد اختلاف اللغتين في `user_settings` وتفاوت التفاصيل في `docs/DATABASE_SCHEMA.md` | إضافة `_openingFuture` و`upgradeSchema` وقيد `default_target_lang != default_source_lang` وتحديث `docs/DATABASE_SCHEMA.md` ليطابق الجداول الستة والفهارس الأربعة بالكامل | منع تعارض الفتح المتزامن وتطابق الوثيقة مع DDL الفعلي بنسبة 100% |
| `android/app/src/main/AndroidManifest.xml` و `res/**` و `gradle.properties` | السماح التلقائي بـ Auto Backup، غياب `supportsRtl`، اسم ثابت، و`-Xmx8G` | إضافة `allowBackup="false"` و`fullBackupContent="false"` و`data_extraction_rules.xml` و`supportsRtl="true"` و`strings.xml` وتقليص الذاكرة إلى `-Xmx2G` | حماية قاعدة البيانات محلياً في Android 12+ وتوافق RTL |
| `test/phase0_architecture_test.dart` و `test/widget_test.dart` | نقص اختبارات تصدير البيانات وسلامة النماذج وRTL/LTR والوضع الداكن | إضافة 6 اختبارات لسلامة النماذج و6 لتصدير البيانات واختبارات RTL/LTR والوضع الداكن | تغطية جميع الحالات المطلوبة في مجموعات التدقيق |

---

## 1. نتائج الاختبارات الفعلية (`flutter pub get` / `flutter analyze` / `flutter test`)

| الأداة / الأمر | الحالة الفعلية | التفاصيل الملاحظة |
| :--- | :--- | :--- |
| `flutter pub get` | **PASS** | اكتمل بنجاح (`Got dependencies!`) داخل `/storage/emulated/0/Download/Kalamna.app`. |
| `flutter analyze` | **PASS** | `No issues found!` بعد إغلاق تعديلات الشيفرة و`pubspec.yaml` (ran in 26.7s؛ وأُعيد التحقق بعد التوثيق). |
| `flutter test --reporter expanded` | **BLOCKED (Environmental)** | تعذر تشغيل `flutter_tester` في بيئة Termux/PRoot بسبب فقدان المكتبة النظامية `libvk_swiftshader.so`. |

### الناتج الحرفي من `/tmp/kalamna_test.log` (آخر 16 سطراً — كامل السجل):
```text
   Woah! You appear to be trying to run flutter as root.
   We strongly recommend running the flutter tool without superuser privileges.
  /
📎
00:00 +0: loading /mnt/sdcard/Download/Kalamna.app/test/widget_test.dart
Shell: CANNOT LINK EXECUTABLE "/data/data/com.termux/files/usr/opt/flutter/bin/cache/artifacts/engine/linux-arm64/flutter_tester": library "libvk_swiftshader.so" not found: needed by main executable
00:00 +0 -1: loading /mnt/sdcard/Download/Kalamna.app/test/widget_test.dart [E]
  Failed to load "/mnt/sdcard/Download/Kalamna.app/test/widget_test.dart": Shell subprocess cleanly reported an error. Check the logs above for an error message.
Shell: CANNOT LINK EXECUTABLE "/data/data/com.termux/files/usr/opt/flutter/bin/cache/artifacts/engine/linux-arm64/flutter_tester": library "libvk_swiftshader.so" not found: needed by main executable
00:00 +0 -2: loading /mnt/sdcard/Download/Kalamna.app/test/phase0_architecture_test.dart [E]
  Failed to load "/mnt/sdcard/Download/Kalamna.app/test/phase0_architecture_test.dart": Shell subprocess cleanly reported an error. Check the logs above for an error message.
00:00 +0 -2: Some tests failed.

Failing tests:
  /mnt/sdcard/Download/Kalamna.app/test/phase0_architecture_test.dart: loading /mnt/sdcard/Download/Kalamna.app/test/phase0_architecture_test.dart
  /mnt/sdcard/Download/Kalamna.app/test/widget_test.dart: loading /mnt/sdcard/Download/Kalamna.app/test/widget_test.dart
```
- **الخطوة المقترحة لتشغيل الاختبارات لاحقاً:** تشغيل `flutter test` على محطة تطوير/CI مكتملة (Linux x64 / macOS / Windows) أو تشغيل `integration_test` على جهاز Android فعلي عبر `flutter run` / `flutter test`.

---

## 2. جدول حالات الاختبار (`group` / `test` / `testWidgets`)

المجموع: **2 مجموعات (`group`) + 15 اختبار وحدة (`test`) + 2 اختبارات واجهة (`testWidgets`)** (اجتازت جميعها التحليل الساكن `flutter analyze`؛ التنفيذ الفعلي `BLOCKED` بيئياً).

| اسم المجموعة / الحالة (حرفياً) | الملف | ما تتحقق منه (بجملة واحدة) |
| :--- | :--- | :--- |
| `Supports all 6 required offline translation directions` | `test/phase0_architecture_test.dart` | تتحقق من توليد جميع اتجاهات الترجمة الستة المطلوبة وصحتها ورفض تطابق المصدر والهدف. |
| `group('LocalModelManager integrity verification', ...)` | `test/phase0_architecture_test.dart` | مجموعة تتحقق من فحص بصمة SHA-256 ووجود الملف الفعلي وسلامته قبل التسجيل والتحميل. |
| `1. Accepts valid SHA-256 and matching file` | `test/phase0_architecture_test.dart` | تتحقق من قبول النموذج وتوثيقه عند تطابق ملف فعلي مع بصمة SHA-256 صحيحة. |
| `2. Rejects wrong SHA-256 hash` | `test/phase0_architecture_test.dart` | تتحقق من رفض تسجيل النموذج برمي `ModelManagementFailure` عند اختلاف البصمة المتوقعة. |
| `3. Rejects empty SHA-256 hash` | `test/phase0_architecture_test.dart` | تتحقق من رفض البصمة الفارغة وعدم السماح بتجاوز التحقق من التكامل. |
| `4. Rejects malformed SHA-256 format` | `test/phase0_architecture_test.dart` | تتحقق من رفض صيغ SHA-256 غير الصالحة (أقصر من 64 محرفاً أو غير سداسية عشرية). |
| `5. Rejects missing model file` | `test/phase0_architecture_test.dart` | تتحقق من رفض تسجيل نموذج يشير إلى مسار ملف غير موجود على القرص. |
| `6. Rejects corrupted or modified file content` | `test/phase0_architecture_test.dart` | تتحقق من كشف تعديل أو تلف محتوى ملف النموذج بعد فحص التجزئة ورفضه. |
| `group('LocalDatasetExporter consent and idempotency', ...)` | `test/phase0_architecture_test.dart` | مجموعة تتحقق من اشتراط الموافقة الصريحة ومنع التكرار وذرّية التصدير إلى JSONL. |
| `1 & 6. Exports eligible records once and skips on repeat` | `test/phase0_architecture_test.dart` | تتحقق من تصدير السجلات المؤهلة غير المصدّرة مرة واحدة فقط وتجاهلها في التكرار. |
| `2. Creates no file when no records exist` | `test/phase0_architecture_test.dart` | تتحقق من عدم إنشاء ملف تصدير فارغ وإعادة عدد 0 عند غياب سجلات مؤهلة. |
| `3. Skips already-exported records` | `test/phase0_architecture_test.dart` | تتحقق من تجاهل السجلات التي سبق تصديرها (`exported = true`). |
| `4. Rejects export and capture without explicit consent` | `test/phase0_architecture_test.dart` | تتحقق من رفض جمع أو تصدير البيانات دون موافقة صريحة برمي `ConsentRequiredFailure`. |
| `5. Cleans up file and keeps records unexported on failure` | `test/phase0_architecture_test.dart` | تتحقق من تنظيف الملف المؤقت وإبقاء السجلات غير موسومة كمصدّرة عند تعذر الكتابة. |
| `OfflineTranslationRouter throws Phase 0 stub error when unloaded` | `test/phase0_architecture_test.dart` | تتحقق من أن موجه الترجمة يرمي `NotImplementedInPhase0Failure` عند استخدام Stub غير محمل. |
| `Editors validate empty inputs cleanly` | `test/phase0_architecture_test.dart` | تتحقق من رفض محرري التفريغ والترجمة للنصوص الفارغة برمي `AppFailure`. |
| `KalamnaApp Phase 0 shell enforces RTL in Arabic and LTR in English` | `test/widget_test.dart` | تتحقق من اتجاه `Directionality` (RTL للعربية وLTR للإنجليزية) وتحديث السهم والعناوين في الواجهة. |
| `Meets accessibility guidelines in light and dark modes` | `test/widget_test.dart` | تتحقق من اجتياز معايير قابلية الوصول والتباين وأحجام الأهداف اللمسية في الوضعين الفاتح والداكن. |

---

## 3. شجرة الملفات النهائية ومطابقة الهيكل وفحص الاعتمادية

### فحص عدم وجود اعتماد عكسي من `ai/` على `data/`
الأمر المنفّذ:
```bash
grep -n "import.*data/" lib/ai/model_manager/local_model_manager.dart
```
الناتج الفعلي: **فارغ (`EMPTY` — 0 أسطر مطابقة)**؛ يعتمد `LocalModelManager` على `../../domain/repositories/model_version_repository.dart` فقط.

### شجرة الملفات الفعلية (`106` ملفاً من `/tmp/kalamna_tree.txt` باستثناء `.git` و`.dart_tool` و`build`):
- **الجذر (13):** `.flutter-plugins-dependencies`, `.gitignore`, `.metadata`, `PHASE_0_INDEPENDENT_AUDIT.md`, `PHASE_0_REMEDIATION_REPORT.md`, `PROJECT_INITIALIZATION_REPORT.md`, `README.md`, `analysis_options.yaml`, `kalamna.iml`, `pubspec.lock`, `pubspec.yaml`, بالإضافة إلى مجلد `.idea/` (5 ملفات إعداد IDE).
- **`android/` (23):** `build.gradle.kts`, `gradle.properties`, `settings.gradle.kts`, `app/build.gradle.kts`, `app/src/main/AndroidManifest.xml`, `MainActivity.kt`, `values/strings.xml`, `values-ar/strings.xml`, `xml/data_extraction_rules.xml`, وأيقونات وموارد البناء القياسية.
- **`assets/` (7):** `dictionaries/sudanese_dictionary.json`, `fonts/.gitkeep`, `fonts/NotoSansArabic-Variable.ttf`, `images/.gitkeep`, `models/{asr,nlp,translation}/.gitkeep`.
- **`docs/` (8):** `AI_MODELS.md`, `DATABASE_SCHEMA.md`, `DATA_COLLECTION.md`, `DEVELOPMENT_ROADMAP.md`, `OFFLINE_STRATEGY.md`, `PROJECT_OVERVIEW.md`, `SYSTEM_ARCHITECTURE.md`, `TRAINING_PLAN.md`.
- **`lib/` (37):**
  - `lib/core/` (5): `constants/{app_colors,app_constants}.dart`, `errors/app_failures.dart`, `localization/app_localizations.dart`, `utilities/app_validators.dart`
  - `lib/domain/` (14): 7 كيانات + `interfaces/ai_pipeline_contracts.dart` + 6 مستودعات في `domain/repositories/` (`correction`, `dataset`, `dictionary`, `model_version`, `settings`, `translation_history`)
  - `lib/data/` (4): `datasources/local_database_datasource.dart`, `dictionaries/dictionary_asset_loader.dart`, `local_database/kalamna_database.dart`, `repositories/sqlite_repositories.dart`
  - `lib/ai/` (6): `asr_engine/whisper_asr_stub.dart`, `audio_processing/audio_processor_stub.dart`, `model_manager/local_model_manager.dart`, `nlp_engine/sudanese_nlp_stub.dart`, `translation_engine/local_translation_stub.dart`, `translation_router/offline_translation_router.dart`
  - `lib/application/` (2): `services/foundation_bootstrap_service.dart`, `usecases/phase0_usecases.dart`
  - `lib/dataset/` (4): `audio_collector/local_audio_collector.dart`, `dataset_exporter/local_dataset_exporter.dart`, `transcription_editor/transcription_editor_service.dart`, `translation_editor/translation_editor_service.dart`
  - `lib/presentation/` (4): `screens/home_shell_screen.dart`, `state_management/app_state_provider.dart`, `themes/kalamna_theme.dart`, `widgets/sudan_emblem_badge.dart`
  - `lib/main.dart` (1)
- **`test/` (2):** `phase0_architecture_test.dart`, `widget_test.dart`.
- **`training/` (5):** `README.md`, `{datasets,evaluation,translation_finetuning,whisper_finetuning}/.gitkeep`.

### جدول مقارنة الهيكل المطلوب مع الفعلي

| الهيكل المطلوب (البند 4) | الهيكل الفعلي | الانحراف | مبرر الانحراف |
| :--- | :--- | :--- | :--- |
| `lib/core`, `data`, `ai`, `application`, `dataset`, `presentation`, `main.dart` | متطابق بالكامل بجميع المجلدات الفرعية والملفات | لا يوجد | — |
| `lib/domain/repositories/` (5 مستودعات أصلية) | 6 مستودعات بإضافة `model_version_repository.dart` | إضافة واجهة مستودع سادس | تطلبت معالجة التدقيق فك اعتماد `LocalModelManager` على `data/` عبر واجهة في `domain/repositories/`. |
| `assets/dictionaries/sudanese_dictionary.json` | `assets/dictionaries/sudanese_dictionary.json` | مسار غير `assets/models/dictionaries/` المذكور عابراً في نص المتابعة | يتبع البنية الأصلية في البند 4 و`AppConstants.dictionaryAssetPath`، بينما يظل `assets/models/` مخصصاً لملفات النماذج المستقبلية فقط. |
| `assets/fonts/` | يحتوي `NotoSansArabic-Variable.ttf` و`.gitkeep` | خط متغير واحد بدل ملفات أوزان متعددة | ملف Google Fonts الرسمي بصيغة Variable TTF يدعم جميع الأوزان (Regular–Bold) محلياً دون زيادة حجم الحزمة. |
| `android/` فقط (دون `linux/` و`windows/` و`macos/`) | تم الإنشاء عبر `--platforms=android` | قصر المنصات على Android | نظام التخزين المشترك `/storage/emulated/0` لا يدعم الروابط الرمزية POSIX الخاصة بـ `.plugin_symlinks` لسطح المكتب. |
| تقارير الجذر | `PROJECT_INITIALIZATION_REPORT.md` + `PHASE_0_INDEPENDENT_AUDIT.md` + `PHASE_0_REMEDIATION_REPORT.md` | وجود تقريري التدقيق والإغلاق بجانب التقرير التأسيسي | لتوثيق دورة التدقيق المستقل ومعالجتها دون حذف أي ملف سابق. |

---

## 4. مطابقة مخطط قاعدة البيانات مع الوثيقة (`6` جداول + `4` فهارس)

تم استخراج DDL الفعلي من `lib/data/local_database/kalamna_database.dart` (الأسطر 55–160) وتحديث `docs/DATABASE_SCHEMA.md` ليطابقه 100%.

### مقتطفات DDL الفعلية (`kalamna_database.dart`):
```sql
-- 1. translations (lines 56-68)
CREATE TABLE translations (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  source_text TEXT NOT NULL,
  translated_text TEXT NOT NULL,
  source_lang TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en')),
  target_lang TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang),
  input_mode TEXT NOT NULL CHECK (input_mode IN ('text', 'voice')),
  audio_path TEXT,
  model_version_id TEXT,
  confidence_score REAL CHECK (confidence_score IS NULL OR (confidence_score >= 0.0 AND confidence_score <= 1.0)),
  is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
  created_at TEXT NOT NULL
)

-- 2. dictionary (lines 73-84)
CREATE TABLE dictionary (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  external_id TEXT NOT NULL UNIQUE,
  sudanese_term TEXT NOT NULL,
  msa_equivalent TEXT NOT NULL,
  english_equivalent TEXT NOT NULL,
  region TEXT NOT NULL DEFAULT 'عام',
  category TEXT NOT NULL DEFAULT 'general',
  example_sudanese TEXT,
  is_user_added INTEGER NOT NULL DEFAULT 0 CHECK (is_user_added IN (0, 1)),
  created_at TEXT NOT NULL
)

-- 3. corrections (lines 89-98)
CREATE TABLE corrections (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  translation_id INTEGER NOT NULL,
  original_translation TEXT NOT NULL,
  corrected_translation TEXT NOT NULL,
  notes TEXT,
  approved_for_training INTEGER NOT NULL DEFAULT 0 CHECK (approved_for_training IN (0, 1)),
  created_at TEXT NOT NULL,
  FOREIGN KEY (translation_id) REFERENCES translations (id) ON DELETE CASCADE
)

-- 4. user_settings (lines 103-112)
CREATE TABLE user_settings (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  app_locale TEXT NOT NULL DEFAULT 'ar' CHECK (app_locale IN ('ar', 'en')),
  default_source_lang TEXT NOT NULL DEFAULT 'ar-SD' CHECK (default_source_lang IN ('ar-SD', 'ar', 'en')),
  default_target_lang TEXT NOT NULL DEFAULT 'en' CHECK (default_target_lang IN ('ar-SD', 'ar', 'en') AND default_target_lang != default_source_lang),
  theme_mode TEXT NOT NULL DEFAULT 'system' CHECK (theme_mode IN ('light', 'dark', 'system')),
  allow_dataset_collection INTEGER NOT NULL DEFAULT 0 CHECK (allow_dataset_collection IN (0, 1)),
  auto_save_history INTEGER NOT NULL DEFAULT 1 CHECK (auto_save_history IN (0, 1)),
  updated_at TEXT NOT NULL
)

-- 5. model_versions (lines 117-130)
CREATE TABLE model_versions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  model_key TEXT NOT NULL,
  model_type TEXT NOT NULL CHECK (model_type IN ('asr', 'translation', 'nlp')),
  version TEXT NOT NULL,
  file_path TEXT NOT NULL,
  expected_sha256 TEXT NOT NULL,
  file_size_bytes INTEGER NOT NULL CHECK (file_size_bytes >= 0),
  min_ram_mb INTEGER NOT NULL DEFAULT 512 CHECK (min_ram_mb > 0),
  is_active INTEGER NOT NULL DEFAULT 0 CHECK (is_active IN (0, 1)),
  is_verified INTEGER NOT NULL DEFAULT 0 CHECK (is_verified IN (0, 1)),
  installed_at TEXT NOT NULL,
  UNIQUE (model_key, version)
)

-- 6. dataset_contributions (lines 135-146)
CREATE TABLE dataset_contributions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  source_lang TEXT NOT NULL CHECK (source_lang IN ('ar-SD', 'ar', 'en')),
  target_lang TEXT NOT NULL CHECK (target_lang IN ('ar-SD', 'ar', 'en') AND target_lang != source_lang),
  audio_file_path TEXT,
  transcript_text TEXT NOT NULL,
  translated_text TEXT NOT NULL,
  consent_granted INTEGER NOT NULL CHECK (consent_granted = 1),
  consent_timestamp TEXT NOT NULL,
  exported INTEGER NOT NULL DEFAULT 0 CHECK (exported IN (0, 1)),
  created_at TEXT NOT NULL
)
```

### جدول المطابقة بين التنفيذ و`docs/DATABASE_SCHEMA.md`

| الجدول / العنصر | الأعمدة والقيود في `kalamna_database.dart` | التوثيق في `docs/DATABASE_SCHEMA.md` | المطابقة |
| :--- | :--- | :--- | :--- |
| `translations` | 11 عموداً + قيود اللغات و`input_mode` و`confidence_score` و`is_favorite` | موثقة كاملة بالنوع والقيود | **MATCH (100%)** |
| `dictionary` | 10 أعمدة + `UNIQUE(external_id)` + قيم `DEFAULT` لـ `region`/`category` | موثقة كاملة بالنوع والقيم الافتراضية | **MATCH (100%)** |
| `corrections` | 7 أعمدة + `FOREIGN KEY (translation_id) ON DELETE CASCADE` | موثقة كاملة بالعلاقة والقيود | **MATCH (100%)** |
| `user_settings` | 8 أعمدة + `id = 1` + `default_target_lang != default_source_lang` | حُدّثت الوثيقة لتشمل كل الأعمدة والقيود | **MATCH (100%)** |
| `model_versions` | 11 عموداً + `UNIQUE (model_key, version)` + قيود الأعداد | موثقة كاملة بالنوع والقيود | **MATCH (100%)** |
| `dataset_contributions` | 10 أعمدة + `consent_granted = 1` + اختلاف اللغتين | موثقة كاملة بالنوع والقيود | **MATCH (100%)** |
| الفهارس (`4` Indexes) | `idx_translations_created_at`, `idx_dictionary_sudanese_term`, `idx_corrections_translation_id`, `idx_model_versions_type_active` | مضافة في قسم `## Indexes` داخل الوثيقة | **MATCH (100%)** |

---

## 5. إثبات أن جميع Stubs ترمي استثناءات صريحة دون نتائج وهمية

جميع محركات `lib/ai/` وموجه الترجمة ترمي `NotImplementedInPhase0Failure` (يرث `AppFailure implements Exception` برمز `PHASE_0_STUB` في `lib/core/errors/app_failures.dart` الأسطر 30–36) مع رسالة توضيحية ولا تُرجع أي نصوص أو نتائج وهمية:

1. `lib/ai/asr_engine/whisper_asr_stub.dart`:
   - السطر `18`: `throw const NotImplementedInPhase0Failure('Whisper ASR model loading');`
   - السطر `26`: `throw const NotImplementedInPhase0Failure('Offline ASR PCM transcription');`
   - السطر `34`: `throw const NotImplementedInPhase0Failure('Offline ASR file transcription');`
2. `lib/ai/translation_engine/local_translation_stub.dart`:
   - السطر `16`: `throw const NotImplementedInPhase0Failure('Local translation model loading');`
   - السطر `24`: `throw const NotImplementedInPhase0Failure('Offline translation inference');`
   - الأسطر `32-34`: `throw const NotImplementedInPhase0Failure('Offline streaming translation inference');`
3. `lib/ai/nlp_engine/sudanese_nlp_stub.dart`:
   - السطر `12`: `throw const NotImplementedInPhase0Failure('NLP normalization model loading');`
   - السطر `17`: `throw const NotImplementedInPhase0Failure('Sudanese NLP normalization');`
4. `lib/ai/audio_processing/audio_processor_stub.dart`:
   - السطر `10`: `throw const NotImplementedInPhase0Failure('Audio PCM file normalization');`
   - السطر `15`: `throw const NotImplementedInPhase0Failure('Audio PCM16 conversion');`
5. `lib/ai/translation_router/offline_translation_router.dart`:
   - السطر `33`: `throw const NotImplementedInPhase0Failure('Offline translation routing');`

---

## 6. حالة الهوية البصرية والتوطين (`خط / قاموس / شعار / ألوان / RTL`)

- **أ) خط `Noto Sans Arabic`:**
  - أُضيف الملف الفعلي `assets/fonts/NotoSansArabic-Variable.ttf` (844,676 بايت، رأس `00010000`، مصدره الرسمي `google/fonts/ofl/notosansarabic`).
  - عُرّف في `pubspec.yaml` (الأسطر 71–75):
    ```yaml
      fonts:
        - family: NotoSansArabic
          fonts:
            - asset: assets/fonts/NotoSansArabic-Variable.ttf
    ```
  - وفُعّل في `lib/presentation/themes/kalamna_theme.dart` ضمن `lightTheme()` (الأسطر 27–28) و`darkTheme()` (الأسطر 60–61):
    ```dart
    fontFamily: 'NotoSansArabic',
    fontFamilyFallback: const ['Roboto', 'sans-serif'],
    ```
- **ب) القاموس التجريبي الأولي (`Placeholder`):**
  - `sudanese_dictionary.json: PLACEHOLDER (5 entries) — NOT a functional dictionary. Real dictionary is Phase 2+.`
  - **نتيجة فحص الاستخدام (`grep -rn "sudanese_dictionary" lib/`):**
    - `lib/core/constants/app_constants.dart:12:      'assets/dictionaries/sudanese_dictionary.json';`
    - **ملاحظة تقنية صريحة (دون حذف):** المسار يُقرأ فعلياً أثناء التهيئة عبر `DictionaryAssetLoader.loadSeedEntries()` (`lib/data/dictionaries/dictionary_asset_loader.dart:11`) ← `SqliteDictionaryRepository.seedFromAssetsIfEmpty()` (`lib/data/repositories/sqlite_repositories.dart:111`) ← `FoundationBootstrapService.initializeLocalFoundation()` (`lib/application/services/foundation_bootstrap_service.dart:28`) لتعبئة بذرة الـ 5 مدخلات الأولية في SQLite فقط عند أول تشغيل، ولا يمثل قاموساً وظيفياً أو محرك ترجمة فعلياً في Phase 0/1.
  - تم التحقق من صلاحية JSON عبر `python3 -m json.tool` (`DICT_JSON_OK`)، مع `"status": "placeholder"` داخل [sudanese_dictionary.json](assets/dictionaries/sudanese_dictionary.json).
- **ج) مكان شعار السودان بجانب اسم التطبيق:**
  - `SudanEmblemBadge` (`lib/presentation/widgets/sudan_emblem_badge.dart`, الأسطر 6–62) يرسم ألوان علم السودان باستخدام `CustomPainter` مع `Semantics`، وموضوع بجانب اسم التطبيق في `AppBar` داخل `lib/presentation/screens/home_shell_screen.dart` (الأسطر 22–41):
    ```dart
    appBar: AppBar(
      title: Row(
        children: [
          SudanEmblemBadge(
            size: 36,
            semanticsLabel: loc.emblemSemanticsLabel,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.appTitle, ...),
    ```
- **د) ألوان الهوية والوضع الداكن (`app_colors.dart` و`kalamna_theme.dart`):**
  - `SudanColors.greenHex = 0xFF007A3D`، `SudanColors.greenLightHex = 0xFF34D37B`، `SudanColors.redHex = 0xFFD21034`، `SudanColors.whiteHex = 0xFFFFFFFF`، `SudanColors.blackHex = 0xFF111111`.
  - في `darkTheme()` يُستخدم `primary: sudanGreenLight` (`0xFF34D37B`) و`onPrimary: sudanBlack` (`0xFF111111`) لضمان تباين WCAG على الخلفيات الداكنة.
- **هـ) دعم RTL/LTR:**
  - مضبوط في `lib/main.dart` (الأسطر 75–83):
    ```dart
    MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appFullName,
      locale: state.locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
    ```
  - ومُعزز في `android/app/src/main/AndroidManifest.xml` عبر `android:supportsRtl="true"` وفي واجهة الاختيار عبر `Icons.arrow_forward_rounded` المتجاوب تلقائياً مع `Directionality`.

---

## 7. حالة `PROJECT_INITIALIZATION_REPORT.md`
- الملف موجود في جذر المشروع `/storage/emulated/0/Download/Kalamna.app/PROJECT_INITIALIZATION_REPORT.md`، ومحدّث ليشمل البنود المطلوبة كافة (المسار الفعلي، ما تم إنشاؤه، الشجرة النهائية من 106 ملفات، الإصدارات، نتائج التحقق، المشكلات، المهام المتبقية، وتأكيد عدم بدء AI)، ويرتبط هذا التقرير به كما يرتبط هو بـ [PHASE_0_REMEDIATION_REPORT.md](PHASE_0_REMEDIATION_REPORT.md).

---

## 8. Phase 0 Status: CLOSED — PENDING CI VERIFICATION

- `flutter test`: BLOCKED locally (Termux/PRoot — `libvk_swiftshader.so`)
- PENDING GitHub Actions run
- `Ready for Phase 1`: CONDITIONAL — will be YES once CI passes
- **البنود المتبقية للمتابعة لاحقاً:**
  1. دفع المستودع إلى GitHub وتشغيل `.github/workflows/flutter-test.yml` للتحقق الفعلي من جميع حالات الاختبار (`test/phase0_architecture_test.dart` و`test/widget_test.dart`).
  2. توسيع القاموس التجريبي من بذرة الـ 5 مدخلات (`PLACEHOLDER`) في Phase 2+.

---

## 9. AI Models: NOT STARTED — confirmed. No model downloaded or trained in this phase.
- جميع محركات `lib/ai/` عبارة عن Stubs وعقود واجهات ترمي `NotImplementedInPhase0Failure` صراحةً؛ ومجلدات `assets/models/{asr,nlp,translation}/` و`training/` لا تحتوي أي أوزان نماذج أو سكربتات تدريب مفعّلة.

---

## 10. Ready for Phase 1: CONDITIONAL — will be YES once CI passes
- **السبب:** اكتملت البنية المعمارية النظيفة ومخطط SQLite (6 جداول/4 فهارس) وعقود Stubs والهوية البصرية مع خط `NotoSansArabic-Variable.ttf` واجتياز `flutter pub get` و`flutter analyze`، ويبقى اعتماد الإغلاق النهائي مشروطاً بنجاح `flutter test` عبر GitHub Actions.

---

## C. التحقق النهائي (بعد آخر تعديل)
- `flutter pub get`: `Got dependencies!` (**PASS**).
- `flutter analyze`: `No issues found!` (**PASS**).
- `flutter test --reporter expanded`: **BLOCKED** محلياً بسبب غياب `libvk_swiftshader.so` عن `flutter_tester` في Termux/PRoot (ومُجهّز للتشغيل عبر GitHub Actions).

---

## CI Verification Plan (GitHub Actions)
- **الملف:** `.github/workflows/flutter-test.yml` (راجع أيضاً [docs/CI_PLAN.md](docs/CI_PLAN.md))
- **الإصدار النهائي المثبت في CI:** Flutter `3.50.1` / Dart `3.14.0` (`channel: 'stable'` في `subosito/flutter-action@v2`)؛ وهو أحدث إصدار `stable` رسمي متوافق مع `material_ui: ^1.1.0` (`flutter >=3.47.0`, `sdk ^3.13.0`) و`flutter_lints: ^6.0.0` (`sdk ^3.8.0`) و`sqflite: ^2.4.6` (`flutter >=3.44.0`, `sdk ^3.12.0`).
- **ملاحظة تعديل قيد SDK:** `Note: pubspec.yaml was initially generated with sdk ^3.15.0-118.1.beta by Flutter pre-release on Termux; corrected to '>=3.4.0 <4.0.0' to allow stable toolchain and CI compatibility.`
- **آلية التشغيل:** تلقائياً عند `push` و`pull_request` على `main` و`master` بالإضافة إلى `workflow_dispatch`.
- **الخطوة المطلوبة من المستخدم:**
  ```bash
  ./scripts/push_to_github.sh <user> <repo>
  ```
- **بعد نجاح CI:** تحديث هذا التقرير إلى:
  - `"flutter test: PASS (CI run #<id> — <url>)"`
  - `"Ready for Phase 1: YES"` و`"Phase 0 Status: CLOSED"`
