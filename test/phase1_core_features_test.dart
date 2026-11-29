import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:kalamna/domain/entities/translation_record.dart';
import 'package:kalamna/domain/entities/user_settings.dart';
import 'package:kalamna/domain/repositories/settings_repository.dart';
import 'package:kalamna/domain/repositories/translation_history_repository.dart';
import 'package:kalamna/main.dart';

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
    'TranslationScreen provides UI and shows stub message without executing AI',
    (WidgetTester tester) async {
      await tester.pumpWidget(const KalamnaApp(autoBootstrap: false));
      await tester.pumpAndSettle();

      await tester.tap(find.text('الترجمة'));
      await tester.pumpAndSettle();

      expect(find.text('النص المراد ترجمته'), findsOneWidget);
      expect(find.text('تحويل'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.enterText(find.byType(TextField), 'مرحب حبابك');
      await tester.pumpAndSettle();

      await tester.tap(find.text('تحويل'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'قيد التطوير — سيتم تفعيل الترجمة المحلية عند ربط نماذج الذكاء الاصطناعي.',
        ),
        findsWidgets,
      );
    },
  );
}
