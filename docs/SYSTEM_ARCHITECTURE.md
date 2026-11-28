# System Architecture — KALAMNA

KALAMNA follows **Clean Architecture** with **Modular Design** and strict dependency inversion so AI engines can be swapped without changing UI or domain rules.

## Layer Breakdown (`lib/`)
1. **`core/`**: Shared constants (`AppConstants`, `SudanColors`), typed failures (`AppFailure`), validation/hashing (`AppValidators`), and localization (`AppLocalizations` supporting Arabic RTL and English LTR).
2. **`domain/`**: Pure business entities (`SupportedLanguage`, `TranslationDirection`, `TranslationRecord`, `DictionaryEntry`, `CorrectionRecord`, `UserSettings`, `ModelVersion`, `DatasetContribution`), all 6 repository contracts (including `ModelVersionRepository`), and abstract AI contracts (`AsrEngine`, `TranslationEngine`, `NlpEngine`, `TranslationRouter`, `ModelManagerContract`).
3. **`data/`**: SQLite schema (`KalamnaDatabase`), `LocalDatabaseDataSource`, asset dictionary loader (`DictionaryAssetLoader`), and all 6 concrete SQLite repository implementations (`Sqlite*Repository`).
4. **`ai/`**: Swappable local AI engine adapters (`asr_engine`, `translation_engine`, `nlp_engine`, `audio_processing`), `OfflineTranslationRouter`, and `LocalModelManager`. In Phase 0, engines are explicit stubs (`NotImplementedInPhase0Failure`).
5. **`application/`**: Orchestration services (`FoundationBootstrapService`) and use cases (`TranslateTextUseCase`, `SearchSudaneseDictionaryUseCase`).
6. **`dataset/`**: Strictly opt-in local dataset capture, transcription/translation editing, and local JSONL export.
7. **`presentation/`**: Sudan-inspired centralized theme (`KalamnaTheme`), `SudanEmblemBadge`, `AppStateProvider`, and `HomeShellScreen`.
