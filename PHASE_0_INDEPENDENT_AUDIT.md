# تقرير التدقيق المستقل — PHASE 0 INDEPENDENT AUDIT (`KALAMNA | كلامنا`)

**المسار المدقَّق:** `/storage/emulated/0/Download/Kalamna.app`  
**نوع الفحص:** Read-Only Technical Audit (قبل تطبيق المعالجة)

---

## ملخص تنفيذي
| التصنيف | العدد |
| :--- | :--- |
| **PASS** | 6 محاور أساسية نجحت جزئياً أو كلياً (هيكل المجلدات، اللغات الست في Domain، مخطط SQLite الأولي، خلو الكود من APIs سحابية، موافقة المستخدم الأولية، والشفافية في Phase 0 Stubs) |
| **FAIL** | 6 مشكلات حرجة/رئيسية في العزل المعماري، التصدير، فحص سلامة النماذج، تباين الوضع الداكن، عكس أسهم الاتجاه بالإنجليزية، وحماية النسخ الاحتياطي في Android 12+ |
| **WARNING** | 9 ملاحظات (تغليف أخطاء SQLite، عقود FFI لـ `whisper.cpp`، عدم حفظ الإعدادات، أسماء Phase غير موحدة في الوثائق، وغياب الخط والأصول الفعلية) |
| **NOT IMPLEMENTED** | محركات Phase 1–4 (تشغيل Whisper، الترجمة الفعلية، شاشات القاموس والسجل والتصحيحات، واختبارات التشغيل الفعلية لـ `flutter_tester` في PRoot) |

---

## 1. PASS
1. **فصل الطبقات في `domain/`:** [lib/domain/](file:///storage/emulated/0/Download/Kalamna.app/lib/domain/entities/supported_language.dart) خالٍ من أي اعتماد على `data/` أو `ai/` أو `presentation/`.
2. **الاتجاهات الستة في Domain:** [supported_language.dart:33-59](file:///storage/emulated/0/Download/Kalamna.app/lib/domain/entities/supported_language.dart#L33-L59) يعرف الاتجاهات الستة ويمنع تطابق المصدر والهدف (`source != target`).
3. **جداول SQLite الستة:** [kalamna_database.dart:35-143](file:///storage/emulated/0/Download/Kalamna.app/lib/data/local_database/kalamna_database.dart#L35-L143) ينشئ الجداول الستة بـ `PRAGMA foreign_keys = ON` وتم التحقق من الـ DDL في `sqlite3`.
4. **Offline First:** لا توجد حزم شبكة في [pubspec.yaml](file:///storage/emulated/0/Download/Kalamna.app/pubspec.yaml) ولا إذن `INTERNET` في [AndroidManifest.xml](file:///storage/emulated/0/Download/Kalamna.app/android/app/src/main/AndroidManifest.xml).
5. **الشفافية في Phase 0:** المحركات في `lib/ai/` ترمي `NotImplementedInPhase0Failure` ولا تدّعي تشغيل الذكاء الاصطناعي.
6. **التحليل الساكن:** `flutter analyze` نجح بـ `No issues found!`.

---

## 2. FAIL
1. **خرق Dependency Inversion في `LocalModelManager` وغياب واجهة المستودع السادس:**  
   - [lib/ai/model_manager/local_model_manager.dart:6,12,20](file:///storage/emulated/0/Download/Kalamna.app/lib/ai/model_manager/local_model_manager.dart#L6-L20): يستورد `../../data/repositories/sqlite_repositories.dart` مباشرة ويعتمد على `SqliteModelVersionStore` الملموس.
2. **تجاوز فحص SHA-256 عند فراغه + عدم تفريغ النموذج السابق:**  
   - [lib/ai/model_manager/local_model_manager.dart:53-55,73-99](file:///storage/emulated/0/Download/Kalamna.app/lib/ai/model_manager/local_model_manager.dart#L53-L99) و [sqlite_repositories.dart:344-380](file:///storage/emulated/0/Download/Kalamna.app/lib/data/repositories/sqlite_repositories.dart#L344-L380): يُرجع `true` إذا كان `expectedSha256` فارغاً، ولا يفرّغ النموذج السابق عند `loadModel`، ويستخدم `ConflictAlgorithm.replace` في `upsertModel`.
3. **تكرار تصدير بيانات التدريب وإنشاء ملفات فارغة:**  
   - [lib/dataset/dataset_exporter/local_dataset_exporter.dart:23-58](file:///storage/emulated/0/Download/Kalamna.app/lib/dataset/dataset_exporter/local_dataset_exporter.dart#L23-L58) و [sqlite_repositories.dart:294-317](file:///storage/emulated/0/Download/Kalamna.app/lib/data/repositories/sqlite_repositories.dart#L294-L317): لا يفلتر `exported = 0` وينشئ ملف `.jsonl` فارغاً حتى مع 0 سجلات، ولا يتحقق `SqliteDatasetRepository` من `allowDatasetCollection`.
4. **عكس أسهم اتجاهات الترجمة في الوضع الإنجليزي (LTR):**  
   - [lib/presentation/screens/home_shell_screen.dart:290-291](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/screens/home_shell_screen.dart#L290-L291): السهم `←` ثابت نصياً مما يعكس جميع الاتجاهات في LTR.
5. **فشل تباين WCAG AA للنص الأخضر في الوضع الداكن:**  
   - [lib/presentation/themes/kalamna_theme.dart:45-66](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/themes/kalamna_theme.dart#L45-L66) و [home_shell_screen.dart:117](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/screens/home_shell_screen.dart#L117): استخدام `#007A3D` كنص على `#1A1D20` أو `#111111` يعطي تبايناً ~3.1–3.45:1 (أقل من 4.5:1).
6. **غياب تعطيل النسخ الاحتياطي السحابي في Android 12+:**  
   - [android/app/src/main/AndroidManifest.xml:5-8](file:///storage/emulated/0/Download/Kalamna.app/android/app/src/main/AndroidManifest.xml#L5-L8): عدم وجود `android:allowBackup="false"` و`android:fullBackupContent="false"` و`android:dataExtractionRules` يسمح للنظام بنسخ قاعدة البيانات المحلية سحابياً افتراضياً.
7. **فشل تشغيل `flutter test` في البيئة الحالية:**  
   - [test/widget_test.dart](file:///storage/emulated/0/Download/Kalamna.app/test/widget_test.dart): أداة `flutter_tester` فشلت بسبب غياب `libvk_swiftshader.so`، لذا اختبارات الواجهة وWCAG غير مختبرة وقت التشغيل.

---

## 3. WARNING
1. **تجاهل `themeMode` وعدم حفظ الإعدادات وإخفاء أخطاء التأسيس:** [app_state_provider.dart:27,60-112](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/state_management/app_state_provider.dart#L27-L112) و [home_shell_screen.dart:15-85](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/screens/home_shell_screen.dart#L15-L85).
2. **ثغرات في `KalamnaDatabase` والمستودعات:** [kalamna_database.dart:10-32,85-95](file:///storage/emulated/0/Download/Kalamna.app/lib/data/local_database/kalamna_database.dart#L10-L95) يفتقد قفل الفتح المتزامن و`onUpgrade` وقيد `default_target_lang != default_source_lang`، كما تسرّب المستودعات `DatabaseException` الخام.
3. **عقود `whisper.cpp` FFI:** [ai_pipeline_contracts.dart:5-26](file:///storage/emulated/0/Download/Kalamna.app/lib/domain/interfaces/ai_pipeline_contracts.dart#L5-L26) يستخدم `List<int>` بدلاً من `Uint8List`/`Int16List`/`Float32List`، وحساب SHA-256 يتم على الخيط الرئيسي ([local_model_manager.dart:57](file:///storage/emulated/0/Download/Kalamna.app/lib/ai/model_manager/local_model_manager.dart#L57)).
4. **ربط `core/` بـ `material_ui`:** [app_localizations.dart:1](file:///storage/emulated/0/Download/Kalamna.app/lib/core/localization/app_localizations.dart#L1).
5. **`DropdownButtonFormField` بدون `Key`:** [home_shell_screen.dart:239-240](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/screens/home_shell_screen.dart#L239-L240).
6. **نصوص عربية/إنجليزية مختلطة وتسمية `Semantics` ثابتة:** [sudan_emblem_badge.dart:14](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/widgets/sudan_emblem_badge.dart#L14) و [home_shell_screen.dart:315-333](file:///storage/emulated/0/Download/Kalamna.app/lib/presentation/screens/home_shell_screen.dart#L315-L333).
7. **إعدادات Android و`pubspec.yaml`:** غياب `android:supportsRtl="true"` والاسم الثابت في [AndroidManifest.xml:5-8](file:///storage/emulated/0/Download/Kalamna.app/android/app/src/main/AndroidManifest.xml#L5-L8)، وإدراج `assets/images/` الفارغ في [pubspec.yaml:68-70](file:///storage/emulated/0/Download/Kalamna.app/pubspec.yaml#L68-L70)، و`-Xmx8G` في [android/gradle.properties:1](file:///storage/emulated/0/Download/Kalamna.app/android/gradle.properties#L1).
8. **تحقق إدخال `TranslationEditorService` والبحث في القاموس:** [translation_editor_service.dart:10-27](file:///storage/emulated/0/Download/Kalamna.app/lib/dataset/translation_editor/translation_editor_service.dart#L10-L27) و [sqlite_repositories.dart:93-142](file:///storage/emulated/0/Download/Kalamna.app/lib/data/repositories/sqlite_repositories.dart#L93-L142).
9. **تباين بسيط في ترقيم المراحل بالوثائق وذكر 6 مستودعات:** [PROJECT_INITIALIZATION_REPORT.md:22](file:///storage/emulated/0/Download/Kalamna.app/PROJECT_INITIALIZATION_REPORT.md#L22) و [docs/OFFLINE_STRATEGY.md:9](file:///storage/emulated/0/Download/Kalamna.app/docs/OFFLINE_STRATEGY.md#L9).

---

## 4. NOT IMPLEMENTED (مؤجل عمداً لما بعد Phase 0)
- تكامل `whisper.cpp` الفعلي والتقاط الصوت (Phase 2).
- نماذج الترجمة المحلية الفعلية وخط `Noto Sans Arabic` `.ttf` وشعار الصورة PNG/SVG (Phase 1–3).
- شاشات السجل والقاموس والتصحيحات وإدارة النماذج وجمع البيانات (Phase 1 & Phase 4).
- التدريب في `training/` بـ PyTorch وHugging Face (Phase 4).
