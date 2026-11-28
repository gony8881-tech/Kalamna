import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../application/services/foundation_bootstrap_service.dart';
import '../../core/errors/app_failures.dart';
import '../../domain/entities/dictionary_entry.dart';
import '../../domain/entities/supported_language.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// مزود الحالة المركزي للمرحلة 0 مع مزامنة وحفظ الإعدادات محلياً في SQLite
class AppStateProvider extends ChangeNotifier {
  final FoundationBootstrapService? _bootstrapService;
  final SettingsRepository? _settingsRepository;

  AppStateProvider({
    FoundationBootstrapService? bootstrapService,
    SettingsRepository? settingsRepository,
    bool autoBootstrap = true,
  }) : this._internal(bootstrapService, settingsRepository, autoBootstrap);

  AppStateProvider._internal(
    this._bootstrapService,
    this._settingsRepository,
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

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  SupportedLanguage get sourceLanguage => _sourceLanguage;
  SupportedLanguage get targetLanguage => _targetLanguage;
  bool get isBootstrapping => _isBootstrapping;
  int get dictionaryCount => _dictionaryCount;
  int get installedModelCount => _installedModelCount;
  List<DictionaryEntry> get previewDictionary => _previewDictionary;
  String? get foundationError => _foundationError;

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
  }

  void toggleLocale() {
    _locale =
        _locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
    _safeNotify();
    unawaited(_persistSettings());
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    _safeNotify();
    unawaited(_persistSettings());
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
