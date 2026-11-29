import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/services/foundation_bootstrap_service.dart';
import '../../application/usecases/phase0_usecases.dart';
import '../../core/errors/app_failures.dart';
import '../../domain/entities/dictionary_entry.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/entities/translation_record.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/translation_history_repository.dart';

/// مزود الحالة المركزي للتطبيق مع مزامنة الإعدادات والسجل والقاموس محلياً في SQLite
class AppStateProvider extends ChangeNotifier {
  final FoundationBootstrapService? _bootstrapService;
  final SettingsRepository? _settingsRepository;
  final TranslationHistoryRepository? _historyRepository;
  final DictionaryRepository? _dictionaryRepository;

  AppStateProvider({
    FoundationBootstrapService? bootstrapService,
    SettingsRepository? settingsRepository,
    TranslationHistoryRepository? historyRepository,
    DictionaryRepository? dictionaryRepository,
    bool autoBootstrap = true,
  }) : this._internal(
          bootstrapService,
          settingsRepository,
          historyRepository,
          dictionaryRepository,
          autoBootstrap,
        );

  AppStateProvider._internal(
    this._bootstrapService,
    this._settingsRepository,
    this._historyRepository,
    this._dictionaryRepository,
    bool autoBootstrap,
  ) {
    if (autoBootstrap && _bootstrapService != null) {
      initializeFoundation();
    }
  }

  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.system;
  SupportedLanguage _sourceLanguage = SupportedLanguage.sudaneseArabic;
  SupportedLanguage _targetLanguage = SupportedLanguage.english;
  bool _allowDatasetCollection = false;
  bool _autoSaveHistory = true;
  bool _isBootstrapping = false;
  bool _isDisposed = false;
  int _dictionaryCount = 0;
  int _installedModelCount = 0;
  List<DictionaryEntry> _previewDictionary = const [];
  String? _foundationError;

  List<TranslationRecord> _history = const [];
  bool _isLoadingHistory = false;
  String? _historyError;

  List<DictionaryEntry> _dictionaryEntries = const [];
  bool _isLoadingDictionary = false;
  String? _dictionaryError;
  String _dictionaryQuery = '';

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  SupportedLanguage get sourceLanguage => _sourceLanguage;
  SupportedLanguage get targetLanguage => _targetLanguage;
  bool get allowDatasetCollection => _allowDatasetCollection;
  bool get autoSaveHistory => _autoSaveHistory;
  bool get isBootstrapping => _isBootstrapping;
  int get dictionaryCount => _dictionaryCount;
  int get installedModelCount => _installedModelCount;
  List<DictionaryEntry> get previewDictionary => _previewDictionary;
  String? get foundationError => _foundationError;

  List<TranslationRecord> get history => _history;
  bool get isLoadingHistory => _isLoadingHistory;
  String? get historyError => _historyError;

  List<DictionaryEntry> get dictionaryEntries => _dictionaryEntries;
  bool get isLoadingDictionary => _isLoadingDictionary;
  String? get dictionaryError => _dictionaryError;
  String get dictionaryQuery => _dictionaryQuery;

  TranslationDirection get currentDirection => TranslationDirection(
        source: _sourceLanguage,
        target: _targetLanguage,
      );

  Future<void> initializeFoundation() async {
    final service = _bootstrapService;
    if (service == null) return;

    _isBootstrapping = true;
    _foundationError = null;
    _safeNotify();

    try {
      final snapshot = await service.initializeLocalFoundation();
      _locale = Locale(snapshot.settings.appLocale);
      _themeMode = _parseThemeMode(snapshot.settings.themeMode);
      _sourceLanguage =
          SupportedLanguage.fromCode(snapshot.settings.defaultSourceLang);
      _targetLanguage =
          SupportedLanguage.fromCode(snapshot.settings.defaultTargetLang);
      _allowDatasetCollection = snapshot.settings.allowDatasetCollection;
      _autoSaveHistory = snapshot.settings.autoSaveHistory;
      _dictionaryCount = snapshot.dictionaryCount;
      _previewDictionary = snapshot.previewEntries;
      _installedModelCount = snapshot.installedModels.length;
    } on AppFailure catch (e) {
      _foundationError = e.message;
    } catch (e) {
      _foundationError = e.toString();
    } finally {
      _isBootstrapping = false;
      _safeNotify();
    }

    if (_historyRepository != null) {
      await loadHistory();
    }
    if (_dictionaryRepository != null) {
      await loadDictionary();
    } else {
      _dictionaryEntries = _previewDictionary;
      _safeNotify();
    }
  }

  Future<void> setLocale(Locale locale) async {
    final normalizedCode = locale.languageCode == 'en' ? 'en' : 'ar';
    if (_locale.languageCode == normalizedCode) return;
    _locale = Locale(normalizedCode);
    _safeNotify();
    await _persistSettings();
  }

  void toggleLocale() {
    unawaited(
      setLocale(
        _locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar'),
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _safeNotify();
    await _persistSettings();
  }

  void toggleThemeMode() {
    unawaited(
      setThemeMode(
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark,
      ),
    );
  }

  Future<void> setAutoSaveHistory(bool value) async {
    if (_autoSaveHistory == value) return;
    _autoSaveHistory = value;
    _safeNotify();
    await _persistSettings();
  }

  Future<void> setAllowDatasetCollection(bool value) async {
    if (_allowDatasetCollection == value) return;
    _allowDatasetCollection = value;
    _safeNotify();
    await _persistSettings();
  }

  Future<void> loadHistory() async {
    final repo = _historyRepository;
    if (repo == null) return;

    _isLoadingHistory = true;
    _historyError = null;
    _safeNotify();

    try {
      final records = await repo.getRecentTranslations();
      _history = List.unmodifiable(records);
    } on AppFailure catch (e) {
      _historyError = e.message;
    } catch (e) {
      _historyError = e.toString();
    } finally {
      _isLoadingHistory = false;
      _safeNotify();
    }
  }

  Future<void> deleteHistoryItem(int id) async {
    final repo = _historyRepository;
    _historyError = null;
    try {
      if (repo != null) {
        await repo.deleteTranslation(id);
      }
      _history = List.unmodifiable(
        _history.where((item) => item.id != id),
      );
      _safeNotify();
    } on AppFailure catch (e) {
      _historyError = e.message;
      _safeNotify();
    }
  }

  Future<void> clearAllHistory() async {
    final repo = _historyRepository;
    _historyError = null;
    try {
      if (repo != null) {
        await repo.clearAllTranslations();
      }
      _history = const [];
      _safeNotify();
    } on AppFailure catch (e) {
      _historyError = e.message;
      _safeNotify();
    }
  }

  Future<void> toggleHistoryFavorite(TranslationRecord record) async {
    final id = record.id;
    if (id == null) return;
    final repo = _historyRepository;
    final nextFavorite = !record.isFavorite;
    _historyError = null;
    try {
      if (repo != null) {
        await repo.toggleFavorite(id, nextFavorite);
      }
      _history = List.unmodifiable(
        _history.map(
          (item) => item.id == id
              ? TranslationRecord(
                  id: item.id,
                  sourceText: item.sourceText,
                  translatedText: item.translatedText,
                  sourceLang: item.sourceLang,
                  targetLang: item.targetLang,
                  inputMode: item.inputMode,
                  audioPath: item.audioPath,
                  modelVersionId: item.modelVersionId,
                  confidenceScore: item.confidenceScore,
                  isFavorite: nextFavorite,
                  createdAt: item.createdAt,
                )
              : item,
        ),
      );
      _safeNotify();
    } on AppFailure catch (e) {
      _historyError = e.message;
      _safeNotify();
    }
  }

  Future<void> loadDictionary() => searchDictionary(_dictionaryQuery);

  Future<void> searchDictionary(String query) async {
    _dictionaryQuery = query;
    final repo = _dictionaryRepository;
    if (repo == null) {
      final normalized = query.trim().toLowerCase();
      _dictionaryEntries = normalized.isEmpty
          ? _previewDictionary
          : _previewDictionary.where((entry) {
              return entry.sudaneseTerm.toLowerCase().contains(normalized) ||
                  entry.msaEquivalent.toLowerCase().contains(normalized) ||
                  entry.englishEquivalent.toLowerCase().contains(normalized) ||
                  entry.region.toLowerCase().contains(normalized) ||
                  (entry.exampleSudanese?.toLowerCase().contains(normalized) ??
                      false);
            }).toList(growable: false);
      _safeNotify();
      return;
    }

    _isLoadingDictionary = true;
    _dictionaryError = null;
    _safeNotify();

    try {
      final useCase = SearchSudaneseDictionaryUseCase(repo);
      final results = await useCase(query);
      _dictionaryEntries = List.unmodifiable(results);
    } on AppFailure catch (e) {
      _dictionaryError = e.message;
    } catch (e) {
      _dictionaryError = e.toString();
    } finally {
      _isLoadingDictionary = false;
      _safeNotify();
    }
  }

  void setSourceLanguage(SupportedLanguage language) {
    if (language == _targetLanguage) {
      _targetLanguage = _sourceLanguage;
    }
    _sourceLanguage = language;
    _safeNotify();
    unawaited(_persistSettings());
  }

  void setTargetLanguage(SupportedLanguage language) {
    if (language == _sourceLanguage) {
      _sourceLanguage = _targetLanguage;
    }
    _targetLanguage = language;
    _safeNotify();
    unawaited(_persistSettings());
  }

  void swapLanguages() {
    final prevSource = _sourceLanguage;
    _sourceLanguage = _targetLanguage;
    _targetLanguage = prevSource;
    _safeNotify();
    unawaited(_persistSettings());
  }

  Future<void> _persistSettings() async {
    final repo = _settingsRepository;
    if (repo == null) return;
    try {
      await repo.saveSettings(
        UserSettings(
          appLocale: _locale.languageCode,
          defaultSourceLang: _sourceLanguage.code,
          defaultTargetLang: _targetLanguage.code,
          themeMode: _serializeThemeMode(_themeMode),
          allowDatasetCollection: _allowDatasetCollection,
          autoSaveHistory: _autoSaveHistory,
          updatedAt: DateTime.now(),
        ),
      );
    } on AppFailure catch (e) {
      _foundationError = e.message;
      _safeNotify();
    }
  }

  static ThemeMode _parseThemeMode(String value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static String _serializeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
