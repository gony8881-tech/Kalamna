# تقرير تأسيس المشروع — PROJECT INITIALIZATION REPORT (Phase 0)

**المشروع:** كلامنا | KALAMNA 🇸🇩  
**الشعار:** كلامنا.. لغتنا تجمعنا.  
**المرحلة الحالية:** `Phase 0: Project Foundation`  
**تقرير المعالجة والإغلاق المرتبط:** [PHASE_0_REMEDIATION_REPORT.md](PHASE_0_REMEDIATION_REPORT.md) (انظر أيضاً: [PHASE_0_INDEPENDENT_AUDIT.md](PHASE_0_INDEPENDENT_AUDIT.md))

---

## 1. المسار الفعلي للمشروع
- `/storage/emulated/0/Download/Kalamna.app`
- تم التحقق قبل البدء من وجود المجلد وإمكانية الوصول إليه (كان فارغاً تماماً دون أي ملفات سابقة)، ولم يتم إنشاء المشروع في أي مسار بديل.

---

## 2. ما تم إنشاؤه فعلياً
1. **مشروع Flutter لمنصة Android:**
   - تم التهيئة عبر `flutter create --project-name kalamna --org com.kalamna --platforms=android /storage/emulated/0/Download/Kalamna.app`.
   - تم ضبط `android/app/build.gradle.kts` (`applicationId = "com.kalamna.kalamna"`, `ndkVersion = "29.0.14206865"`, `minSdk = 26`).
   - تم ضبط `android/app/src/main/AndroidManifest.xml` باسم التطبيق `كلامنا | KALAMNA` وإضافة إذن `android.permission.RECORD_AUDIO` دون إضافة إذن إنترنت أو أي خدمات سحابية.
2. **الهيكل المعماري (Clean Architecture + Modular Design):**
   - `lib/core/`: الثوابت (`app_constants.dart`, `app_colors.dart`)، الأخطاء (`app_failures.dart`)، الأدوات (`app_validators.dart`)، والتوطين العربي/الإنجليزي (`app_localizations.dart` مع RTL/LTR).
   - `lib/domain/`: كيانات اللغات والاتجاهات الستة (`supported_language.dart`)، السجلات، القاموس، التصحيحات، الإعدادات، النماذج، مساهمات البيانات، واجهات المستودعات، وعقود محركات الذكاء الاصطناعي القابلة للاستبدال (`ai_pipeline_contracts.dart`).
   - `lib/data/`: مخطط قاعدة بيانات SQLite من 6 جداول (`kalamna_database.dart`)، مصدر البيانات المحلي، محمّل بذرة القاموس، وتنفيذ المستودعات الستة (`sqlite_repositories.dart`).
   - `lib/ai/`: هياكل Stub غير مفعّلة للمرحلة 0 (`audio_processor_stub.dart`, `whisper_asr_stub.dart`, `local_translation_stub.dart`, `sudanese_nlp_stub.dart`)، موجه الترجمة (`offline_translation_router.dart`)، ومدير النماذج المحلي (`local_model_manager.dart`) للتحقق من السلامة والتوافق وإدارة الذاكرة وتبديل الإصدارات.
   - `lib/application/`: خدمات التأسيس وحالات الاستخدام (`foundation_bootstrap_service.dart`, `phase0_usecases.dart`).
   - `lib/dataset/`: وحدات جمع الصوت وتحرير التفريغ والترجمة والتصدير المحلي (`local_audio_collector.dart`, `transcription_editor_service.dart`, `translation_editor_service.dart`, `local_dataset_exporter.dart`) مع حراسة إلزامية للموافقة الصريحة.
   - `lib/presentation/`: السمة المركزية المستوحاة من علم السودان (`kalamna_theme.dart`)، مكان الشعار (`sudan_emblem_badge.dart`)، إدارة الحالة (`app_state_provider.dart`)، وشاشة التأسيس (`home_shell_screen.dart`).
3. **الأصول والقاموس والتدريب والتوثيق:**
   - بذرة القاموس الأولية `assets/dictionaries/sudanese_dictionary.json` (5 عبارات سودانية مع الفصحى والإنجليزية).
   - مجلدات الأصول (`assets/models/{asr,translation,nlp}`, `assets/fonts`, `assets/images`) بملفات `.gitkeep` فقط دون تنزيل أي نماذج أو وضع نماذج وهمية.
   - مساحة التدريب `training/` مع `training/README.md` ومجلدات فارغة (`.gitkeep`).
   - جميع ملفات التوثيق الثمانية داخل `docs/`.

---

## 3. شجرة الملفات (الملاحظة الفعلية — 106 ملفاً بعد استكمال الإغلاق باستثناء `.dart_tool` و`build` و`.git`)
```text
Kalamna.app/
├── .metadata
├── PHASE_0_INDEPENDENT_AUDIT.md
├── PHASE_0_REMEDIATION_REPORT.md
├── PROJECT_INITIALIZATION_REPORT.md
├── README.md
├── analysis_options.yaml
├── kalamna.iml
├── pubspec.lock
├── pubspec.yaml
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/
│   │       ├── AndroidManifest.xml
│   │       └── res/
│   │           ├── values/strings.xml
│   │           ├── values-ar/strings.xml
│   │           └── xml/data_extraction_rules.xml
│   ├── build.gradle.kts
│   ├── gradle.properties
│   └── settings.gradle.kts
├── assets/
│   ├── dictionaries/sudanese_dictionary.json
│   ├── fonts/
│   │   ├── .gitkeep
│   │   └── NotoSansArabic-Variable.ttf
│   ├── images/.gitkeep
│   └── models/
│       ├── asr/.gitkeep
│       ├── nlp/.gitkeep
│       └── translation/.gitkeep
├── docs/
│   ├── AI_MODELS.md
│   ├── DATABASE_SCHEMA.md
│   ├── DATA_COLLECTION.md
│   ├── DEVELOPMENT_ROADMAP.md
│   ├── OFFLINE_STRATEGY.md
│   ├── PROJECT_OVERVIEW.md
│   ├── SYSTEM_ARCHITECTURE.md
│   └── TRAINING_PLAN.md
├── lib/
│   ├── ai/
│   │   ├── asr_engine/whisper_asr_stub.dart
│   │   ├── audio_processing/audio_processor_stub.dart
│   │   ├── model_manager/local_model_manager.dart
│   │   ├── nlp_engine/sudanese_nlp_stub.dart
│   │   ├── translation_engine/local_translation_stub.dart
│   │   └── translation_router/offline_translation_router.dart
│   ├── application/
│   │   ├── services/foundation_bootstrap_service.dart
│   │   └── usecases/phase0_usecases.dart
│   ├── core/
│   │   ├── constants/app_colors.dart
│   │   ├── constants/app_constants.dart
│   │   ├── errors/app_failures.dart
│   │   ├── localization/app_localizations.dart
│   │   └── utilities/app_validators.dart
│   ├── data/
│   │   ├── datasources/local_database_datasource.dart
│   │   ├── dictionaries/dictionary_asset_loader.dart
│   │   ├── local_database/kalamna_database.dart
│   │   └── repositories/sqlite_repositories.dart
│   ├── dataset/
│   │   ├── audio_collector/local_audio_collector.dart
│   │   ├── dataset_exporter/local_dataset_exporter.dart
│   │   ├── transcription_editor/transcription_editor_service.dart
│   │   └── translation_editor/translation_editor_service.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── correction_record.dart
│   │   │   ├── dataset_contribution.dart
│   │   │   ├── dictionary_entry.dart
│   │   │   ├── model_version.dart
│   │   │   ├── supported_language.dart
│   │   │   ├── translation_record.dart
│   │   │   └── user_settings.dart
│   │   ├── interfaces/ai_pipeline_contracts.dart
│   │   └── repositories/
│   │       ├── correction_repository.dart
│   │       ├── dataset_repository.dart
│   │       ├── dictionary_repository.dart
│   │       ├── model_version_repository.dart
│   │       ├── settings_repository.dart
│   │       └── translation_history_repository.dart
│   ├── main.dart
│   └── presentation/
│       ├── screens/home_shell_screen.dart
│       ├── state_management/app_state_provider.dart
│       ├── themes/kalamna_theme.dart
│       └── widgets/sudan_emblem_badge.dart
├── test/
│   ├── phase0_architecture_test.dart
│   └── widget_test.dart
└── training/
    ├── README.md
    ├── datasets/.gitkeep
    ├── evaluation/.gitkeep
    ├── translation_finetuning/.gitkeep
    └── whisper_finetuning/.gitkeep
```

---

## 4. التقنيات والإصدارات الفعلية
- **Flutter:** `3.51.0-0.2.pre` (channel `stable`)
- **Dart:** `3.15.0-118.1.beta` (`linux_arm64`)
- **الحزم المثبتة في `pubspec.yaml` / `pubspec.lock`:**
  - `flutter_localizations` (SDK)
  - `material_ui: ^1.1.0`
  - `provider: ^6.1.5+1`
  - `sqflite: ^2.4.2` (المثبتة فعلياً `2.4.6`)
  - `path: ^1.9.1`
  - `path_provider: ^2.1.5` (المثبتة فعلياً `2.1.6`)
  - `crypto: ^3.0.6` (المثبتة فعلياً `3.0.8`)
  - `cupertino_icons: ^1.0.8` (المثبتة فعلياً `1.0.9`)
  - `flutter_lints: ^6.0.0`
- **إعداد Android (`android/app/build.gradle.kts`):** `compileSdk = flutter.compileSdkVersion`, `ndkVersion = "29.0.14206865"`, `minSdk = 26`.

---

## 5. نتائج الاختبارات والتحقق (الفعلية)
1. **بنية المجلدات والملفات:** تم التحقق منها بنجاح عبر `find`.
2. **صلاحية JSON وXML (`sudanese_dictionary.json` و`AndroidManifest.xml`):** نجح (`JSON_AND_XML_OK`).
3. **`flutter pub get`:** نجح بالكامل (exit code `0`، `Got dependencies!`).
4. **`flutter analyze` (بعد آخر تعديل):** نجح بالكامل (`No issues found! (ran in 43.8s)`).
5. **`flutter test`:** **لم ينجح في تشغيل `flutter_tester`** داخل بيئة Termux/PRoot لعدم توفر المكتبة النظامية `libvk_swiftshader.so`:
   - نص الخطأ الفعلي: `CANNOT LINK EXECUTABLE ".../linux-arm64/flutter_tester": library "libvk_swiftshader.so" not found: needed by main executable`.
   - لذلك لم يتم تنفيذ اختبارات `test/widget_test.dart` وقت التشغيل هنا، ويجب تشغيلها على بيئة تحتوي على `libvk_swiftshader.so` أو جهاز Android/محطة تطوير مكتملة.

---

## 6. المشكلات والملاحظات التي ظهرت
1. **بيئة `flutter test` على الجهاز:** أداة `linux-arm64/flutter_tester` تتطلب `libvk_swiftshader.so` غير المتوفرة في نظام Termux/PRoot الحالي.
2. **طبيعة التخزين العام `/storage/emulated/0`:** نظام الملفات المشترك في أندرويد (FUSE/sdcardfs) لا يدعم الروابط الرمزية (POSIX symlinks). تم تجنب مشكلات `.plugin_symlinks` في هذه المرحلة عبر قصر التهيئة على منصة Android (`--platforms=android`)، لكن يُنصح بالانتباه مستقبلاً عند تشغيل أوامر Gradle/NDK أو إضافة حزم سطح مكتب على `/storage/emulated/0`.
3. **خط `Noto Sans Arabic`:** تم تنزيل وتضمين ملف الخط الفعلي `assets/fonts/NotoSansArabic-Variable.ttf` (844,676 بايت)، وتعريف عائلة `NotoSansArabic` في `pubspec.yaml`، وتفعيله في `KalamnaTheme.lightTheme()` و`KalamnaTheme.darkTheme()` داخل `lib/presentation/themes/kalamna_theme.dart`.

---

## 7. المهام المتبقية (للمراحل القادمة)
- **Phase 1:** بناء شاشات الترجمة والسجل والقاموس والتصحيحات والإعدادات وإدارة النماذج، وتشغيل اختبارات `flutter test` الفعلية على جهاز Android أو بيئة CI تحتوي `libvk_swiftshader.so`.
- **Phase 2:** دمج محرك الصوت والتعرف على الكلام المحلي (`whisper.cpp`) عبر FFI.
- **Phase 3:** دمج نماذج الترجمة المحلية المكمّمة للاتجاهات الستة ومعالجة اللغة الطبيعية للهجة السودانية.
- **Phase 4:** تفعيل استوديو جمع البيانات الاختياري وتصدير JSONL وتنفيذ خط أنابيب التدريب في `training/`.

---

## 8. تأكيد حالة Phase 0 والربط المرجعي
نؤكد التزاماً كاملاً بقيود **Phase 0: Project Foundation**:
- **لم يتم** بدء تدريب Whisper أو أي نموذج ذكاء اصطناعي.
- **لم يتم** تنزيل أي نماذج ذكاء اصطناعي كبيرة أو وضع ملفات نماذج وهمية قابلة للتشغيل.
- **لم يتم** تنفيذ الترجمة الفعلية أو ربط أي API سحابي أو خدمات مدفوعة.
- **لم يتم** الادعاء بأن وظائف الذكاء الاصطناعي تعمل الآن؛ جميع محركات `lib/ai/` هي عقود وStubs واضحة ترمي `NotImplementedInPhase0Failure` للدمج في المراحل التالية بعد موافقتك.
- **اتجاهات الترجمة الستة وقاعدة البيانات:** تم تضمين جميع الاتجاهات الستة (`ar-SD` ↔ `en`، `ar-SD` ↔ `ar`، `ar` ↔ `en`)، وجداول SQLite الستة مع 4 فهارس وقيود النزاهة والخصوصية المحلية (`allowBackup="false"` و`consent_granted = 1`).
- **تقرير المعالجة والإغلاق الكامل:** [PHASE_0_REMEDIATION_REPORT.md](PHASE_0_REMEDIATION_REPORT.md).
