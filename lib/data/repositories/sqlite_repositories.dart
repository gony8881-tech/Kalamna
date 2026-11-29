import 'package:sqflite/sqflite.dart';

import '../../core/errors/app_failures.dart';
import '../../core/utilities/app_validators.dart';
import '../../domain/entities/correction_record.dart';
import '../../domain/entities/dataset_contribution.dart';
import '../../domain/entities/dictionary_entry.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/entities/translation_record.dart';
import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/correction_repository.dart';
import '../../domain/repositories/dataset_repository.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../../domain/repositories/model_version_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/translation_history_repository.dart';
import '../datasources/local_database_datasource.dart';
import '../dictionaries/dictionary_asset_loader.dart';

/// دالة مساعدة موحدة لتحويل أخطاء SQLite إلى [DatabaseFailure]
Future<T> _guardDb<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on AppFailure {
    rethrow;
  } on DatabaseException catch (e) {
    throw DatabaseFailure(e.toString());
  } catch (e) {
    throw DatabaseFailure('Unexpected local database error: $e');
  }
}

class SqliteTranslationHistoryRepository
    implements TranslationHistoryRepository {
  final LocalDatabaseDataSource _dataSource;

  const SqliteTranslationHistoryRepository(this._dataSource);

  @override
  Future<int> saveTranslation(TranslationRecord record) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      return db.insert('translations', {
        'source_text': record.sourceText,
        'translated_text': record.translatedText,
        'source_lang': record.sourceLang,
        'target_lang': record.targetLang,
        'input_mode': record.inputMode,
        'audio_path': record.audioPath,
        'model_version_id': record.modelVersionId,
        'confidence_score': record.confidenceScore,
        'is_favorite': record.isFavorite ? 1 : 0,
        'created_at': record.createdAt.toIso8601String(),
      });
    });
  }

  @override
  Future<List<TranslationRecord>> getRecentTranslations({int limit = 50}) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query(
        'translations',
        orderBy: 'created_at DESC',
        limit: limit,
      );
      return rows.map(_mapTranslation).toList();
    });
  }

  @override
  Future<void> toggleFavorite(int id, bool isFavorite) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.update(
        'translations',
        {'is_favorite': isFavorite ? 1 : 0},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<void> deleteTranslation(int id) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.delete('translations', where: 'id = ?', whereArgs: [id]);
    });
  }

  @override
  Future<void> clearAllTranslations() {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.delete('translations');
    });
  }

  TranslationRecord _mapTranslation(Map<String, Object?> row) {
    return TranslationRecord(
      id: row['id'] as int?,
      sourceText: row['source_text'] as String,
      translatedText: row['translated_text'] as String,
      sourceLang: row['source_lang'] as String,
      targetLang: row['target_lang'] as String,
      inputMode: row['input_mode'] as String,
      audioPath: row['audio_path'] as String?,
      modelVersionId: row['model_version_id'] as String?,
      confidenceScore: (row['confidence_score'] as num?)?.toDouble(),
      isFavorite: (row['is_favorite'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

class SqliteDictionaryRepository implements DictionaryRepository {
  final LocalDatabaseDataSource _dataSource;
  final DictionaryAssetLoader _assetLoader;

  const SqliteDictionaryRepository(this._dataSource, this._assetLoader);

  @override
  Future<void> seedFromAssetsIfEmpty() {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final entries = await _assetLoader.loadSeedEntries();
      final batch = db.batch();
      for (final entry in entries) {
        batch.insert(
          'dictionary',
          {
            'external_id': entry.externalId,
            'sudanese_term': entry.sudaneseTerm,
            'msa_equivalent': entry.msaEquivalent,
            'english_equivalent': entry.englishEquivalent,
            'region': entry.region,
            'category': entry.category,
            'example_sudanese': entry.exampleSudanese,
            'is_user_added': entry.isUserAdded ? 1 : 0,
            'created_at': entry.createdAt.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<List<DictionaryEntry>> getAllTerms() {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query('dictionary', orderBy: 'id ASC');
      return rows.map(_mapEntry).toList();
    });
  }

  @override
  Future<List<DictionaryEntry>> searchTerms(String query) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final escaped = query
          .trim()
          .replaceAll(r'\', r'\\')
          .replaceAll('%', r'\%')
          .replaceAll('_', r'\_');
      final pattern = '%$escaped%';
      final rows = await db.query(
        'dictionary',
        where:
            "sudanese_term LIKE ? ESCAPE '\\' OR "
            "msa_equivalent LIKE ? ESCAPE '\\' OR "
            "english_equivalent LIKE ? ESCAPE '\\' OR "
            "region LIKE ? ESCAPE '\\' OR "
            "category LIKE ? ESCAPE '\\' OR "
            "COALESCE(example_sudanese, '') LIKE ? ESCAPE '\\'",
        whereArgs: [pattern, pattern, pattern, pattern, pattern, pattern],
        orderBy: 'id ASC',
      );
      return rows.map(_mapEntry).toList();
    });
  }

  @override
  Future<int> addEntry(DictionaryEntry entry) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      return db.insert('dictionary', {
        'external_id': entry.externalId,
        'sudanese_term': entry.sudaneseTerm,
        'msa_equivalent': entry.msaEquivalent,
        'english_equivalent': entry.englishEquivalent,
        'region': entry.region,
        'category': entry.category,
        'example_sudanese': entry.exampleSudanese,
        'is_user_added': entry.isUserAdded ? 1 : 0,
        'created_at': entry.createdAt.toIso8601String(),
      });
    });
  }

  DictionaryEntry _mapEntry(Map<String, Object?> row) {
    return DictionaryEntry(
      id: row['id'] as int?,
      externalId: row['external_id'] as String,
      sudaneseTerm: row['sudanese_term'] as String,
      msaEquivalent: row['msa_equivalent'] as String,
      englishEquivalent: row['english_equivalent'] as String,
      region: row['region'] as String,
      category: row['category'] as String,
      exampleSudanese: row['example_sudanese'] as String?,
      isUserAdded: (row['is_user_added'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

class SqliteCorrectionRepository implements CorrectionRepository {
  final LocalDatabaseDataSource _dataSource;

  const SqliteCorrectionRepository(this._dataSource);

  @override
  Future<int> saveCorrection(CorrectionRecord correction) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      return db.insert('corrections', {
        'translation_id': correction.translationId,
        'original_translation': correction.originalTranslation,
        'corrected_translation': correction.correctedTranslation,
        'notes': correction.notes,
        'approved_for_training': correction.approvedForTraining ? 1 : 0,
        'created_at': correction.createdAt.toIso8601String(),
      });
    });
  }

  @override
  Future<List<CorrectionRecord>> getCorrectionsForTranslation(
    int translationId,
  ) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query(
        'corrections',
        where: 'translation_id = ?',
        whereArgs: [translationId],
        orderBy: 'created_at DESC',
      );
      return rows
          .map(
            (row) => CorrectionRecord(
              id: row['id'] as int?,
              translationId: row['translation_id'] as int,
              originalTranslation: row['original_translation'] as String,
              correctedTranslation: row['corrected_translation'] as String,
              notes: row['notes'] as String?,
              approvedForTraining:
                  (row['approved_for_training'] as int? ?? 0) == 1,
              createdAt: DateTime.parse(row['created_at'] as String),
            ),
          )
          .toList();
    });
  }
}

class SqliteSettingsRepository implements SettingsRepository {
  final LocalDatabaseDataSource _dataSource;

  const SqliteSettingsRepository(this._dataSource);

  @override
  Future<UserSettings> loadSettings() {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query('user_settings', where: 'id = 1');
      if (rows.isEmpty) {
        final defaults = UserSettings(updatedAt: DateTime.now());
        await saveSettings(defaults);
        return defaults;
      }
      final row = rows.first;
      return UserSettings(
        appLocale: row['app_locale'] as String,
        defaultSourceLang: row['default_source_lang'] as String,
        defaultTargetLang: row['default_target_lang'] as String,
        themeMode: row['theme_mode'] as String,
        allowDatasetCollection:
            (row['allow_dataset_collection'] as int? ?? 0) == 1,
        autoSaveHistory: (row['auto_save_history'] as int? ?? 1) == 1,
        updatedAt: DateTime.parse(row['updated_at'] as String),
      );
    });
  }

  @override
  Future<void> saveSettings(UserSettings settings) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.insert(
        'user_settings',
        {
          'id': 1,
          'app_locale': settings.appLocale,
          'default_source_lang': settings.defaultSourceLang,
          'default_target_lang': settings.defaultTargetLang,
          'theme_mode': settings.themeMode,
          'allow_dataset_collection': settings.allowDatasetCollection ? 1 : 0,
          'auto_save_history': settings.autoSaveHistory ? 1 : 0,
          'updated_at': settings.updatedAt.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }
}

class SqliteDatasetRepository implements DatasetRepository {
  final LocalDatabaseDataSource _dataSource;

  const SqliteDatasetRepository(this._dataSource);

  @override
  Future<int> saveContribution(DatasetContribution contribution) {
    return _guardDb(() async {
      if (!contribution.consentGranted) {
        throw const ConsentRequiredFailure();
      }
      if (!AppValidators.isNonEmptyText(contribution.transcriptText) ||
          !AppValidators.isNonEmptyText(contribution.translatedText)) {
        throw const AppFailure(
          code: 'INVALID_CONTRIBUTION',
          message: 'Transcript and translation text must not be empty.',
        );
      }

      final db = await _dataSource.db;
      final settingsRows = await db.query(
        'user_settings',
        columns: ['allow_dataset_collection'],
        where: 'id = 1',
      );
      final collectionEnabled = settingsRows.isNotEmpty &&
          (settingsRows.first['allow_dataset_collection'] as int? ?? 0) == 1;
      if (!collectionEnabled) {
        throw const ConsentRequiredFailure();
      }

      final consentTimestamp = contribution.consentTimestamp?.trim();
      return db.insert('dataset_contributions', {
        'source_lang': contribution.sourceLang,
        'target_lang': contribution.targetLang,
        'audio_file_path': contribution.audioFilePath,
        'transcript_text': contribution.transcriptText.trim(),
        'translated_text': contribution.translatedText.trim(),
        'consent_granted': 1,
        'consent_timestamp':
            (consentTimestamp != null && consentTimestamp.isNotEmpty)
                ? consentTimestamp
                : DateTime.now().toIso8601String(),
        'exported': contribution.exported ? 1 : 0,
        'created_at': contribution.createdAt.toIso8601String(),
      });
    });
  }

  @override
  Future<List<DatasetContribution>> getConsentedContributions() {
    return _queryContributions(where: 'consent_granted = 1');
  }

  @override
  Future<List<DatasetContribution>> getPendingConsentedContributions() {
    return _queryContributions(where: 'consent_granted = 1 AND exported = 0');
  }

  Future<List<DatasetContribution>> _queryContributions({
    required String where,
  }) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query(
        'dataset_contributions',
        where: where,
        orderBy: 'created_at DESC',
      );
      return rows
          .map(
            (row) => DatasetContribution(
              id: row['id'] as int?,
              sourceLang: row['source_lang'] as String,
              targetLang: row['target_lang'] as String,
              audioFilePath: row['audio_file_path'] as String?,
              transcriptText: row['transcript_text'] as String,
              translatedText: row['translated_text'] as String,
              consentGranted: (row['consent_granted'] as int? ?? 0) == 1,
              consentTimestamp: row['consent_timestamp'] as String?,
              exported: (row['exported'] as int? ?? 0) == 1,
              createdAt: DateTime.parse(row['created_at'] as String),
            ),
          )
          .toList();
    });
  }

  @override
  Future<void> markAsExported(List<int> ids) {
    return _guardDb(() async {
      if (ids.isEmpty) return;
      final db = await _dataSource.db;
      final placeholders = List.filled(ids.length, '?').join(',');
      await db.update(
        'dataset_contributions',
        {'exported': 1},
        where: 'id IN ($placeholders)',
        whereArgs: ids,
      );
    });
  }
}

class SqliteModelVersionRepository implements ModelVersionRepository {
  final LocalDatabaseDataSource _dataSource;

  const SqliteModelVersionRepository(this._dataSource);

  @override
  Future<List<ModelVersion>> getAllModels() {
    return _guardDb(() async {
      final db = await _dataSource.db;
      final rows = await db.query('model_versions', orderBy: 'installed_at DESC');
      return rows.map(_mapModel).toList();
    });
  }

  @override
  Future<void> upsertModel(ModelVersion model) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.rawInsert(
        '''
        INSERT INTO model_versions (
          model_key, model_type, version, file_path, expected_sha256,
          file_size_bytes, min_ram_mb, is_active, is_verified, installed_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(model_key, version) DO UPDATE SET
          model_type = excluded.model_type,
          file_path = excluded.file_path,
          expected_sha256 = excluded.expected_sha256,
          file_size_bytes = excluded.file_size_bytes,
          min_ram_mb = excluded.min_ram_mb,
          is_active = excluded.is_active,
          is_verified = excluded.is_verified,
          installed_at = excluded.installed_at
        ''',
        [
          model.modelKey,
          model.modelType.name,
          model.version,
          model.filePath,
          model.expectedSha256,
          model.fileSizeBytes,
          model.minRamMb,
          model.isActive ? 1 : 0,
          model.isVerified ? 1 : 0,
          model.installedAt.toIso8601String(),
        ],
      );
    });
  }

  @override
  Future<void> setActiveModel(ModelVersion model) {
    return _guardDb(() async {
      final db = await _dataSource.db;
      await db.transaction((txn) async {
        await txn.update(
          'model_versions',
          {'is_active': 0},
          where: 'model_type = ?',
          whereArgs: [model.modelType.name],
        );
        final updatedCount = await txn.update(
          'model_versions',
          {'is_active': 1, 'is_verified': 1},
          where: 'model_key = ? AND version = ?',
          whereArgs: [model.modelKey, model.version],
        );
        if (updatedCount == 0) {
          throw DatabaseFailure(
            'Model ${model.modelKey} v${model.version} is not registered in model_versions.',
          );
        }
      });
    });
  }

  ModelVersion _mapModel(Map<String, Object?> row) {
    final typeName = row['model_type'] as String;
    final type = LocalModelType.values.firstWhere(
      (value) => value.name == typeName,
      orElse: () => LocalModelType.translation,
    );
    return ModelVersion(
      id: row['id'] as int?,
      modelKey: row['model_key'] as String,
      modelType: type,
      version: row['version'] as String,
      filePath: row['file_path'] as String,
      expectedSha256: row['expected_sha256'] as String,
      fileSizeBytes: row['file_size_bytes'] as int,
      minRamMb: row['min_ram_mb'] as int,
      isActive: (row['is_active'] as int? ?? 0) == 1,
      isVerified: (row['is_verified'] as int? ?? 0) == 1,
      installedAt: DateTime.parse(row['installed_at'] as String),
    );
  }
}
