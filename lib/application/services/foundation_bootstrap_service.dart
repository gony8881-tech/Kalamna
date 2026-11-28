import '../../domain/entities/dictionary_entry.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../../domain/repositories/settings_repository.dart';

/// خدمة التطبيق المسؤولة عن تهيئة البيانات المحلية الأولية دون تشغيل أي اتصال سحابي
class FoundationBootstrapService {
  final SettingsRepository _settingsRepository;
  final DictionaryRepository _dictionaryRepository;
  final ModelManagerContract _modelManager;

  const FoundationBootstrapService({
    required SettingsRepository settingsRepository,
    required DictionaryRepository dictionaryRepository,
    required ModelManagerContract modelManager,
  }) : this._internal(settingsRepository, dictionaryRepository, modelManager);

  const FoundationBootstrapService._internal(
    this._settingsRepository,
    this._dictionaryRepository,
    this._modelManager,
  );

  Future<FoundationSnapshot> initializeLocalFoundation() async {
    final settings = await _settingsRepository.loadSettings();
    await _dictionaryRepository.seedFromAssetsIfEmpty();
    final dictionaryEntries = await _dictionaryRepository.getAllTerms();
    final installedModels = await _modelManager.listInstalledModels();

    return FoundationSnapshot(
      settings: settings,
      dictionaryCount: dictionaryEntries.length,
      previewEntries: dictionaryEntries.take(5).toList(),
      installedModels: installedModels,
    );
  }
}

class FoundationSnapshot {
  final UserSettings settings;
  final int dictionaryCount;
  final List<DictionaryEntry> previewEntries;
  final List<ModelVersion> installedModels;

  const FoundationSnapshot({
    required this.settings,
    required this.dictionaryCount,
    required this.previewEntries,
    required this.installedModels,
  });
}
