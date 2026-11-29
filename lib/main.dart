import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'ai/asr_engine/whisper_asr_stub.dart';
import 'ai/model_manager/local_model_manager.dart';
import 'ai/nlp_engine/sudanese_nlp_stub.dart';
import 'ai/translation_engine/local_translation_stub.dart';
import 'ai/translation_engine/onnx_translation_engine.dart';
import 'ai/translation_engine/stub_translation_engine.dart';
import 'ai/translation_engine/translation_engine.dart';
import 'application/services/foundation_bootstrap_service.dart';
import 'core/constants/app_constants.dart';
import 'data/datasources/local_database_datasource.dart';
import 'data/dictionaries/dictionary_asset_loader.dart';
import 'data/local_database/kalamna_database.dart';
import 'data/repositories/sqlite_repositories.dart';
import 'domain/repositories/dictionary_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/repositories/translation_history_repository.dart';
import 'presentation/screens/home_shell_screen.dart';
import 'presentation/state_management/app_state_provider.dart';
import 'presentation/themes/kalamna_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = KalamnaDatabase();
  final dataSource = LocalDatabaseDataSource(dbHelper);
  final dictionaryRepo =
      SqliteDictionaryRepository(dataSource, DictionaryAssetLoader());
  final settingsRepo = SqliteSettingsRepository(dataSource);
  final historyRepo = SqliteTranslationHistoryRepository(dataSource);
  final modelRepo = SqliteModelVersionRepository(dataSource);

  final modelManager = LocalModelManager(
    modelRepository: modelRepo,
    asrEngine: WhisperAsrEngineStub(),
    translationEngine: LocalTranslationEngineStub(),
    nlpEngine: SudaneseNlpEngineStub(),
  );

  final bootstrapService = FoundationBootstrapService(
    settingsRepository: settingsRepo,
    dictionaryRepository: dictionaryRepo,
    modelManager: modelManager,
  );

  runApp(
    KalamnaApp(
      bootstrapService: bootstrapService,
      settingsRepository: settingsRepo,
      historyRepository: historyRepo,
      dictionaryRepository: dictionaryRepo,
      modelManager: modelManager,
    ),
  );
}

/// الجذر الرئيسي لتطبيق كلامنا | KALAMNA
class KalamnaApp extends StatelessWidget {
  final FoundationBootstrapService? bootstrapService;
  final SettingsRepository? settingsRepository;
  final TranslationHistoryRepository? historyRepository;
  final DictionaryRepository? dictionaryRepository;
  final LocalModelManager? modelManager;
  final TranslationEngine? translationEngine;
  final bool autoBootstrap;

  const KalamnaApp({
    super.key,
    this.bootstrapService,
    this.settingsRepository,
    this.historyRepository,
    this.dictionaryRepository,
    this.modelManager,
    this.translationEngine,
    this.autoBootstrap = true,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppStateProvider>(
          create: (_) => AppStateProvider(
            bootstrapService: bootstrapService,
            settingsRepository: settingsRepository,
            historyRepository: historyRepository,
            dictionaryRepository: dictionaryRepository,
            modelManager: modelManager,
            autoBootstrap: autoBootstrap,
          ),
        ),
        ProxyProvider<AppStateProvider, TranslationEngine>(
          update: (_, state, __) {
            if (translationEngine != null) {
              return translationEngine!;
            }
            if (state.activeTranslationModelKey ==
                LocalModelManager.stubTranslationModelKey) {
              return const StubTranslationEngine();
            }
            return OnnxTranslationEngine(
              modelFilePath: state.activeTranslationModelPath,
            );
          },
        ),
      ],
      child: Consumer<AppStateProvider>(
        builder: (context, state, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: AppConstants.appFullName,
            locale: state.locale,
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: KalamnaTheme.lightTheme(),
            darkTheme: KalamnaTheme.darkTheme(),
            themeMode: state.themeMode,
            home: const HomeShellScreen(),
          );
        },
      ),
    );
  }
}
