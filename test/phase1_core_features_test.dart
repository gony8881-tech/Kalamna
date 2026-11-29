import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:kalamna/ai/model_manager/local_model_manager.dart';
import 'package:kalamna/ai/nlp_engine/sudanese_nlp_stub.dart';
import 'package:kalamna/ai/translation_engine/local_translation_stub.dart';
import 'package:kalamna/ai/translation_engine/onnx_translation_engine.dart';
import 'package:kalamna/ai/translation_engine/stub_translation_engine.dart';
import 'package:kalamna/ai/translation_engine/translation_engine.dart';
import 'package:kalamna/domain/entities/dictionary_entry.dart';
import 'package:kalamna/domain/entities/model_version.dart';
import 'package:kalamna/domain/entities/supported_language.dart';
import 'package:kalamna/domain/entities/translation_record.dart';
import 'package:kalamna/domain/entities/user_settings.dart';
import 'package:kalamna/domain/interfaces/ai_pipeline_contracts.dart' as contracts;
import 'package:kalamna/domain/repositories/dictionary_repository.dart';
import 'package:kalamna/domain/repositories/model_version_repository.dart';
import 'package:kalamna/domain/repositories/settings_repository.dart';
import 'package:kalamna/domain/repositories/translation_history_repository.dart';
import 'package:kalamna/main.dart';
import 'package:kalamna/presentation/screens/home_shell_screen.dart';
import 'package:kalamna/presentation/screens/splash_screen.dart';
import 'package:kalamna/presentation/screens/translation_screen.dart';
import 'package:kalamna/presentation/state_management/app_state_provider.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  UserSettings current = UserSettings(updatedAt: DateTime(2026));
  int saveCalls = 0;

  @override
  Future<UserSettings> loadSettings() async => current;

  @override
  Future<void> saveSettings(UserSettings settings) async {
    saveCalls++;
    current = settings;
  }
}

class _InMemoryHistoryRepository implements TranslationHistoryRepository {
  final List<TranslationRecord> items;
  int clearAllCalls = 0;
  final List<int> deletedIds = [];

  _InMemoryHistoryRepository([List<TranslationRecord>? initial])
      : items = List.of(initial ?? const []);

  @override
  Future<void> clearAllTranslations() async {
    clearAllCalls++;
    items.clear();
  }

  @override
  Future<void> deleteTranslation(int id) async {
    deletedIds.add(id);
    items.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<TranslationRecord>> getRecentTranslations({int limit = 50}) async {
    return items.take(limit).toList();
  }

  @override
  Future<int> saveTranslation(TranslationRecord record) async {
    final nextId = (items.isEmpty ? 0 : items.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b)) + 1;
    items.add(
      TranslationRecord(
        id: nextId,
        sourceText: record.sourceText,
        translatedText: record.translatedText,
        sourceLang: record.sourceLang,
        targetLang: record.targetLang,
        inputMode: record.inputMode,
        audioPath: record.audioPath,
        modelVersionId: record.modelVersionId,
        confidenceScore: record.confidenceScore,
        isFavorite: record.isFavorite,
        createdAt: record.createdAt,
      ),
    );
    return nextId;
  }

  @override
  Future<void> toggleFavorite(int id, bool isFavorite) async {
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.id == id) {
        items[i] = TranslationRecord(
          id: item.id,
          sourceText: item.sourceText,
          translatedText: item.translatedText,
          sourceLang: item.sourceLang,
          targetLang: item.targetLang,
          inputMode: item.inputMode,
          audioPath: item.audioPath,
          modelVersionId: item.modelVersionId,
          confidenceScore: item.confidenceScore,
          isFavorite: isFavorite,
          createdAt: item.createdAt,
        );
      }
    }
  }
}

class _InMemoryDictionaryRepository implements DictionaryRepository {
  final List<DictionaryEntry> entries;

  _InMemoryDictionaryRepository(this.entries);

  @override
  Future<int> addEntry(DictionaryEntry entry) async {
    entries.add(entry);
    return entries.length;
  }

  @override
  Future<List<DictionaryEntry>> getAllTerms() async => List.unmodifiable(entries);

  @override
  Future<List<DictionaryEntry>> searchTerms(String query) async {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return getAllTerms();
    return entries.where((entry) {
      return entry.sudaneseTerm.toLowerCase().contains(normalized) ||
          entry.msaEquivalent.toLowerCase().contains(normalized) ||
          entry.englishEquivalent.toLowerCase().contains(normalized) ||
          entry.region.toLowerCase().contains(normalized) ||
          (entry.exampleSudanese?.toLowerCase().contains(normalized) ?? false);
    }).toList(growable: false);
  }

  @override
  Future<void> seedFromAssetsIfEmpty() async {}
}

class _RecordingTranslationEngine implements TranslationEngine {
  final Completer<String> completer = Completer<String>();
  String? lastText;
  String? lastSourceLang;
  String? lastTargetLang;

  @override
  Future<String> translate(
    String text,
    String sourceLang,
    String targetLang,
  ) {
    lastText = text;
    lastSourceLang = sourceLang;
    lastTargetLang = targetLang;
    return completer.future;
  }
}

class _InMemoryModelVersionRepo implements ModelVersionRepository {
  final List<ModelVersion> models = [];

  @override
  Future<List<ModelVersion>> getAllModels() async => List.unmodifiable(models);

  @override
  Future<void> setActiveModel(ModelVersion model) async {
    for (var i = 0; i < models.length; i++) {
      final item = models[i];
      if (item.modelType == model.modelType) {
        final isMatch =
            item.modelKey == model.modelKey && item.version == model.version;
        models[i] = ModelVersion(
          id: item.id ?? (i + 1),
          modelKey: item.modelKey,
          modelType: item.modelType,
          version: item.version,
          filePath: item.filePath,
          expectedSha256: item.expectedSha256,
          fileSizeBytes: item.fileSizeBytes,
          minRamMb: item.minRamMb,
          isActive: isMatch,
          isVerified: isMatch ? true : item.isVerified,
          installedAt: item.installedAt,
        );
      }
    }
  }

  @override
  Future<void> upsertModel(ModelVersion model) async {
    models.removeWhere(
      (m) => m.modelKey == model.modelKey && m.version == model.version,
    );
    models.add(model);
  }
}

class _StubAsrEngine implements contracts.AsrEngine {
  @override
  String get engineId => 'stub_asr';
  @override
  bool get isLoaded => false;
  @override
  Future<void> loadModel(ModelVersion model) async {}
  @override
  Future<String> transcribeFile(
    String audioFilePath, {
    required SupportedLanguage languageHint,
  }) async =>
      '';
  @override
  Future<String> transcribePcm(
    Float32List pcm16Khz, {
    required SupportedLanguage languageHint,
  }) async =>
      '';
  @override
  Future<void> unload() async {}
}

void main() {
  testWidgets(
    'SettingsScreen persists language and dark/light theme to SettingsRepository',
    (WidgetTester tester) async {
      final settingsRepo = _InMemorySettingsRepository();

      await tester.pumpWidget(
        KalamnaApp(
          settingsRepository: settingsRepo,
          autoBootstrap: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();

      expect(find.text('لغة التطبيق'), findsOneWidget);
      expect(find.text('مظهر التطبيق'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.tap(find.text('الإنجليزية (LTR)'));
      await tester.pumpAndSettle();

      expect(settingsRepo.current.appLocale, 'en');
      expect(find.text('App Language'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(settingsRepo.current.themeMode, 'dark');
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(settingsRepo.current.themeMode, 'light');
      expect(settingsRepo.saveCalls, greaterThanOrEqualTo(3));
    },
  );

  testWidgets(
    'HistoryScreen shows empty state, deletes single entry, and clears all',
    (WidgetTester tester) async {
      final historyRepo = _InMemoryHistoryRepository([
        TranslationRecord(
          id: 1,
          sourceText: 'أزيك يا زول',
          translatedText: 'How are you, friend',
          sourceLang: 'ar-SD',
          targetLang: 'en',
          inputMode: 'text',
          createdAt: DateTime(2026, 11, 29),
        ),
        TranslationRecord(
          id: 2,
          sourceText: 'كويس شديد',
          translatedText: 'Very good',
          sourceLang: 'ar-SD',
          targetLang: 'en',
          inputMode: 'text',
          createdAt: DateTime(2026, 11, 29),
        ),
      ]);

      await tester.pumpWidget(
        KalamnaApp(
          historyRepository: historyRepo,
          autoBootstrap: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('السجل'));
      await tester.pumpAndSettle();

      expect(find.text('أزيك يا زول'), findsOneWidget);
      expect(find.text('كويس شديد'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // حذف سجل واحد
      await tester.tap(find.byTooltip('حذف السجل').first);
      await tester.pumpAndSettle();

      expect(historyRepo.deletedIds, [1]);
      expect(find.text('أزيك يا زول'), findsNothing);
      expect(find.text('كويس شديد'), findsOneWidget);

      // مسح الكل مع التأكيد
      await tester.tap(find.text('مسح الكل'));
      await tester.pumpAndSettle();
      expect(find.text('مسح جميع السجلات'), findsOneWidget);

      await tester.tap(find.text('مسح الكل').last);
      await tester.pumpAndSettle();

      expect(historyRepo.clearAllCalls, 1);
      expect(find.text('سجل الترجمات فارغ حالياً'), findsOneWidget);
    },
  );

  testWidgets(
    'TranslationScreen uses injected TranslationEngine with loading state and microphone button',
    (WidgetTester tester) async {
      final injectedEngine = _RecordingTranslationEngine();
      final historyRepo = _InMemoryHistoryRepository();

      await tester.pumpWidget(
        KalamnaApp(
          historyRepository: historyRepo,
          translationEngine: injectedEngine,
          autoBootstrap: false,
        ),
      );
      await tester.pumpAndSettle();

      // التأكد من إزالة بطاقة المطورين من الشاشة الرئيسية
      expect(
        find.text('المرحلة 1: الوظائف الأساسية (بدون نماذج الذكاء الاصطناعي بعد)'),
        findsNothing,
      );

      await tester.tap(find.text('الترجمة'));
      await tester.pumpAndSettle();

      expect(find.text('النص المراد ترجمته'), findsOneWidget);
      expect(find.text('ترجمة'), findsOneWidget);
      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.enterText(find.byType(TextField), 'مرحب حبابك');
      await tester.pumpAndSettle();

      await tester.tap(find.text('ترجمة'));
      await tester.pump();

      expect(find.text('جاري الترجمة...'), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(injectedEngine.lastText, 'مرحب حبابك');
      expect(injectedEngine.lastSourceLang, 'ar-SD');
      expect(injectedEngine.lastTargetLang, 'en');

      injectedEngine.completer.complete(
        'Translation Engine will be integrated here',
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('Translation Engine will be integrated here'),
        findsOneWidget,
      );

      // التحقق من حفظ الترجمة في السجل تلقائياً
      expect(historyRepo.items.length, 1);
      expect(historyRepo.items.first.sourceText, 'مرحب حبابك');
      expect(
        historyRepo.items.first.translatedText,
        'Translation Engine will be integrated here',
      );

      // التحقق من زر الميكروفون
      await tester.tap(find.byTooltip('الإدخال الصوتي'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('التعرف على الصوت سيتوفر قريباً'),
        findsOneWidget,
      );

      // التحقق من ظهور الترجمة المحفوظة في شاشة السجل
      await tester.tap(find.text('السجل'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('مرحب حبابك'), findsOneWidget);
      expect(
        find.text('Translation Engine will be integrated here'),
        findsOneWidget,
      );

      // تشغيل المحرك الوهمي داخل runAsync حتى لا يعلق مؤقت Future.delayed في FakeAsync
      final stubResult = await tester.runAsync(
        () => const StubTranslationEngine(
          simulatedDelay: Duration.zero,
        ).translate('مرحب', 'ar-SD', 'en'),
      );
      expect(stubResult, 'Translation Engine will be integrated here');
    },
  );

  testWidgets(
    'DictionaryScreen displays all 5 seeded entries and filters by Arabic or English query',
    (WidgetTester tester) async {
      final createdAt = DateTime(2026, 11, 29);
      final dictionaryRepo = _InMemoryDictionaryRepository([
        DictionaryEntry(
          id: 1,
          externalId: 'sd_001',
          sudaneseTerm: 'أبشر',
          msaEquivalent: 'أبشر بالخير / تم الأمر',
          englishEquivalent: 'Consider it done / Gladly',
          region: 'عام',
          category: 'greetings_and_courtesy',
          exampleSudanese: 'أبشر يا زول، الموضوع ده منتهي.',
          createdAt: createdAt,
        ),
        DictionaryEntry(
          id: 2,
          externalId: 'sd_002',
          sudaneseTerm: 'يا زول',
          msaEquivalent: 'يا رجل / يا صديقي',
          englishEquivalent: 'Hey friend / buddy',
          region: 'عام',
          category: 'social_address',
          exampleSudanese: 'يا زول أخبارك شنو؟',
          createdAt: createdAt,
        ),
        DictionaryEntry(
          id: 3,
          externalId: 'sd_003',
          sudaneseTerm: 'كيفنك',
          msaEquivalent: 'كيف حالك',
          englishEquivalent: 'How are you?',
          region: 'الوسط',
          category: 'greetings_and_courtesy',
          exampleSudanese: 'كيفنك وكيف الأهل؟',
          createdAt: createdAt,
        ),
        DictionaryEntry(
          id: 4,
          externalId: 'sd_004',
          sudaneseTerm: 'كويس شديد',
          msaEquivalent: 'جيد جداً',
          englishEquivalent: 'Very good',
          region: 'عام',
          category: 'common_expressions',
          exampleSudanese: 'الشغل ماشي كويس شديد.',
          createdAt: createdAt,
        ),
        DictionaryEntry(
          id: 5,
          externalId: 'sd_005',
          sudaneseTerm: 'مافي عوجة',
          msaEquivalent: 'لا توجد مشكلة / الأمر على ما يرام',
          englishEquivalent: 'No problem / All is well',
          region: 'عام',
          category: 'common_expressions',
          exampleSudanese: 'اطمئن، مافي عوجة خالص.',
          createdAt: createdAt,
        ),
      ]);

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        KalamnaApp(
          dictionaryRepository: dictionaryRepo,
          autoBootstrap: false,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('القاموس'));
      await tester.pumpAndSettle();

      expect(find.text('5 مدخل'), findsOneWidget);
      expect(find.text('أبشر'), findsOneWidget);
      expect(find.text('يا زول'), findsOneWidget);
      expect(find.text('كيفنك'), findsOneWidget);
      expect(find.text('كويس شديد'), findsOneWidget);
      expect(find.text('مافي عوجة'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // بحث بالعربية
      await tester.enterText(find.byType(TextField), 'كيفنك');
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byType(Card), matching: find.text('كيفنك')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(Card), matching: find.text('أبشر')),
        findsNothing,
      );

      // بحث بالإنجليزية
      await tester.enterText(find.byType(TextField), 'Very good');
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byType(Card), matching: find.text('كويس شديد')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(Card), matching: find.text('كيفنك')),
        findsNothing,
      );

      // حالة عدم وجود نتائج
      await tester.enterText(find.byType(TextField), 'nonexistent_term_xyz');
      await tester.pumpAndSettle();

      expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
    },
  );

  test(
    'LocalModelManager resolves models directory, checks model files, and switches active model',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('kalamna_models_');
      try {
        final modelRepo = _InMemoryModelVersionRepo();
        final manager = LocalModelManager(
          modelRepository: modelRepo,
          asrEngine: _StubAsrEngine(),
          translationEngine: LocalTranslationEngineStub(),
          nlpEngine: SudaneseNlpEngineStub(),
          documentsDirectoryProvider: () async => tempDir,
        );

        final modelsDir = await manager.getModelsDirectory();
        expect(await modelsDir.exists(), isTrue);
        expect(
          await manager.hasModelInDirectory(
            LocalModelManager.sudaneseOnnxFileName,
          ),
          isFalse,
        );

        final onnxFile = File(
          '${modelsDir.path}/${LocalModelManager.sudaneseOnnxFileName}',
        );
        await onnxFile.writeAsBytes([1, 2, 3, 4], flush: true);

        expect(
          await manager.hasModelInDirectory(
            LocalModelManager.sudaneseOnnxFileName,
          ),
          isTrue,
        );
        final files = await manager.listLocalModelFiles();
        expect(files.length, 1);

        final provider = AppStateProvider(modelManager: manager);
        await provider.selectTranslationModel(
          LocalModelManager.sudaneseOnnxModelKey,
        );

        expect(
          provider.activeTranslationModelKey,
          LocalModelManager.sudaneseOnnxModelKey,
        );
        expect(provider.isSelectedModelOnDisk, isTrue);

        final allModels = await modelRepo.getAllModels();
        expect(allModels.length, 1);
        expect(allModels.first.isActive, isTrue);
        expect(
          allModels.first.modelKey,
          LocalModelManager.sudaneseOnnxModelKey,
        );

        await provider.selectTranslationModel(
          LocalModelManager.stubTranslationModelKey,
        );
        final updatedModels = await modelRepo.getAllModels();
        final activeModel = updatedModels.firstWhere((m) => m.isActive);
        expect(activeModel.modelKey, LocalModelManager.stubTranslationModelKey);
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    },
  );

  testWidgets(
    'SettingsScreen switches translation model dynamically and updates TranslationEngine',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const KalamnaApp(autoBootstrap: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();

      expect(find.text('محرك الترجمة'), findsOneWidget);
      expect(find.text('النموذج الافتراضي (Stub)'), findsOneWidget);

      await tester.tap(find.text('النموذج الافتراضي (Stub)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('النموذج السوداني (قيد التطوير)').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.text('ملف النموذج غير منزّل بعد في مجلد models/'),
        findsOneWidget,
      );

      await tester.tap(find.text('الترجمة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final translationContext = tester.element(find.byType(TranslationScreen));
      final resolvedEngine = Provider.of<TranslationEngine>(
        translationContext,
        listen: false,
      );
      expect(resolvedEngine, isA<OnnxTranslationEngine>());
    },
  );

  testWidgets(
    'SplashScreen scales logo from 0.5 to 1.0 and navigates to HomeShellScreen after 2 seconds',
    (WidgetTester tester) async {
      await tester.pumpWidget(const KalamnaApp(autoBootstrap: false));

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(HomeShellScreen), findsNothing);

      final splashLogo = find
          .descendant(
            of: find.byType(SplashScreen),
            matching: find.byType(Image),
          )
          .first;
      expect(splashLogo, findsOneWidget);

      final splashScaffold = tester.widget<Scaffold>(
        find
            .descendant(
              of: find.byType(SplashScreen),
              matching: find.byType(Scaffold),
            )
            .first,
      );
      expect(splashScaffold.backgroundColor, const Color(0xFF111111));

      final logoScaleFinder = find
          .ancestor(
            of: splashLogo,
            matching: find.byType(ScaleTransition),
          )
          .first;

      final initialScale = tester.widget<ScaleTransition>(logoScaleFinder);
      expect(initialScale.scale.value, closeTo(0.5, 0.01));

      // بعد مرور ثانية واحدة يكتمل التوسع إلى الحجم الطبيعي 1.0
      await tester.pump(const Duration(seconds: 1));
      final midScale = tester.widget<ScaleTransition>(logoScaleFinder);
      expect(midScale.scale.value, closeTo(1.0, 0.01));
      expect(find.byType(SplashScreen), findsOneWidget);

      // بعد مرور الثانيتين واكتمال الانتقال تظهر الشاشة الرئيسية
      await tester.pumpAndSettle();
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(HomeShellScreen), findsOneWidget);
      expect(find.text('كلامنا | KALAMNA'), findsOneWidget);
    },
  );
}
