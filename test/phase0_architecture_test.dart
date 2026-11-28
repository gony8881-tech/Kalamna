import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:kalamna/ai/model_manager/local_model_manager.dart';
import 'package:kalamna/ai/nlp_engine/sudanese_nlp_stub.dart';
import 'package:kalamna/ai/translation_engine/local_translation_stub.dart';
import 'package:kalamna/ai/translation_router/offline_translation_router.dart';
import 'package:kalamna/core/errors/app_failures.dart';
import 'package:kalamna/core/utilities/app_validators.dart';
import 'package:kalamna/dataset/audio_collector/local_audio_collector.dart';
import 'package:kalamna/dataset/dataset_exporter/local_dataset_exporter.dart';
import 'package:kalamna/dataset/transcription_editor/transcription_editor_service.dart';
import 'package:kalamna/dataset/translation_editor/translation_editor_service.dart';
import 'package:kalamna/domain/entities/correction_record.dart';
import 'package:kalamna/domain/entities/dataset_contribution.dart';
import 'package:kalamna/domain/entities/model_version.dart';
import 'package:kalamna/domain/entities/supported_language.dart';
import 'package:kalamna/domain/interfaces/ai_pipeline_contracts.dart';
import 'package:kalamna/domain/repositories/correction_repository.dart';
import 'package:kalamna/domain/repositories/dataset_repository.dart';
import 'package:kalamna/domain/repositories/model_version_repository.dart';

class _InMemoryModelVersionRepository implements ModelVersionRepository {
  final List<ModelVersion> items = [];

  @override
  Future<List<ModelVersion>> getAllModels() async => List.unmodifiable(items);

  @override
  Future<void> setActiveModel(ModelVersion model) async {}

  @override
  Future<void> upsertModel(ModelVersion model) async {
    items.removeWhere(
      (m) => m.modelKey == model.modelKey && m.version == model.version,
    );
    items.add(model);
  }
}

class _DummyAsrEngine implements AsrEngine {
  @override
  String get engineId => 'dummy_asr';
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

class _InMemoryDatasetRepository implements DatasetRepository {
  final List<DatasetContribution> contributions = [];
  bool failOnMarkExported = false;

  @override
  Future<List<DatasetContribution>> getConsentedContributions() async =>
      contributions.where((c) => c.consentGranted).toList();

  @override
  Future<List<DatasetContribution>> getPendingConsentedContributions() async =>
      contributions.where((c) => c.consentGranted && !c.exported).toList();

  @override
  Future<void> markAsExported(List<int> ids) async {
    if (failOnMarkExported) {
      throw const DatabaseFailure('Simulated failure marking exported');
    }
    for (var i = 0; i < contributions.length; i++) {
      final item = contributions[i];
      if (item.id != null && ids.contains(item.id)) {
        contributions[i] = DatasetContribution(
          id: item.id,
          sourceLang: item.sourceLang,
          targetLang: item.targetLang,
          audioFilePath: item.audioFilePath,
          transcriptText: item.transcriptText,
          translatedText: item.translatedText,
          consentGranted: item.consentGranted,
          consentTimestamp: item.consentTimestamp,
          exported: true,
          createdAt: item.createdAt,
        );
      }
    }
  }

  @override
  Future<int> saveContribution(DatasetContribution contribution) async {
    if (!contribution.consentGranted) {
      throw const ConsentRequiredFailure();
    }
    contributions.add(contribution);
    return contributions.length;
  }
}

class _InMemoryCorrectionRepository implements CorrectionRepository {
  @override
  Future<List<CorrectionRecord>> getCorrectionsForTranslation(
    int translationId,
  ) async =>
      const [];

  @override
  Future<int> saveCorrection(CorrectionRecord correction) async => 1;
}

void main() {
  test('Supports all 6 required offline translation directions', () {
    expect(TranslationDirection.supportedDirections.length, 6);
    for (final direction in TranslationDirection.supportedDirections) {
      expect(direction.isValid, isTrue);
    }
  });

  group('LocalModelManager integrity verification', () {
    late Directory tempDir;
    late File modelFile;
    late String validHash;
    late LocalModelManager manager;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('kalamna_model_test_');
      modelFile = File('${tempDir.path}/test_model.bin');
      final bytes = 'kalamna-offline-model-content'.codeUnits;
      await modelFile.writeAsBytes(bytes, flush: true);
      validHash = AppValidators.sha256FromBytes(bytes);

      manager = LocalModelManager(
        modelRepository: _InMemoryModelVersionRepository(),
        asrEngine: _DummyAsrEngine(),
        translationEngine: LocalTranslationEngineStub(),
        nlpEngine: SudaneseNlpEngineStub(),
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('1. Accepts valid SHA-256 and matching file', () async {
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: modelFile.path,
        expectedSha256: validHash,
        fileSizeBytes: await modelFile.length(),
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isTrue);
    });

    test('2. Rejects wrong SHA-256 hash', () async {
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: modelFile.path,
        expectedSha256: '0' * 64,
        fileSizeBytes: await modelFile.length(),
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isFalse);
    });

    test('3. Rejects empty SHA-256 hash', () async {
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: modelFile.path,
        expectedSha256: '',
        fileSizeBytes: await modelFile.length(),
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isFalse);
    });

    test('4. Rejects malformed SHA-256 format', () async {
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: modelFile.path,
        expectedSha256: 'not-a-valid-hex-digest',
        fileSizeBytes: await modelFile.length(),
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isFalse);
    });

    test('5. Rejects missing model file', () async {
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: '${tempDir.path}/missing.bin',
        expectedSha256: validHash,
        fileSizeBytes: 100,
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isFalse);
    });

    test('6. Rejects corrupted or modified file content', () async {
      final sizeBefore = await modelFile.length();
      await modelFile.writeAsString('corrupted-bytes-differ-from-hash');
      final model = ModelVersion(
        modelKey: 'whisper-small',
        modelType: LocalModelType.asr,
        version: '1.0.0',
        filePath: modelFile.path,
        expectedSha256: validHash,
        fileSizeBytes: sizeBefore,
        minRamMb: 512,
        installedAt: DateTime.now(),
      );
      expect(await manager.verifyModelIntegrity(model), isFalse);
    });
  });

  group('LocalDatasetExporter consent and idempotency', () {
    late Directory tempDir;
    late _InMemoryDatasetRepository repo;
    late LocalDatasetExporter exporter;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('kalamna_export_test_');
      repo = _InMemoryDatasetRepository();
      exporter = LocalDatasetExporter(
        repo,
        exportRootProvider: () async => tempDir,
      );
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('1 & 6. Exports eligible records once and skips on repeat', () async {
      repo.contributions.add(
        DatasetContribution(
          id: 1,
          sourceLang: 'ar-SD',
          targetLang: 'en',
          transcriptText: 'كيفنك',
          translatedText: 'How are you?',
          consentGranted: true,
          consentTimestamp: '2026-11-28T00:00:00Z',
          exported: false,
          createdAt: DateTime.now(),
        ),
      );

      final firstResult = await exporter.exportConsentedDatasetToJsonl(
        userConfirmedExport: true,
      );
      expect(firstResult.hasExportedFile, isTrue);
      expect(firstResult.exportedCount, 1);
      expect(await firstResult.file!.exists(), isTrue);
      expect(repo.contributions.first.exported, isTrue);

      final secondResult = await exporter.exportConsentedDatasetToJsonl(
        userConfirmedExport: true,
      );
      expect(secondResult.hasExportedFile, isFalse);
      expect(secondResult.exportedCount, 0);
    });

    test('2. Creates no file when no records exist', () async {
      final result = await exporter.exportConsentedDatasetToJsonl(
        userConfirmedExport: true,
      );
      expect(result.hasExportedFile, isFalse);
      expect(result.exportedCount, 0);
      expect(await Directory('${tempDir.path}/kalamna_exports').exists(), isFalse);
    });

    test('3. Skips already-exported records', () async {
      repo.contributions.add(
        DatasetContribution(
          id: 2,
          sourceLang: 'ar-SD',
          targetLang: 'ar',
          transcriptText: 'أبشر',
          translatedText: 'أبشر بالخير',
          consentGranted: true,
          consentTimestamp: '2026-11-28T00:00:00Z',
          exported: true,
          createdAt: DateTime.now(),
        ),
      );

      final result = await exporter.exportConsentedDatasetToJsonl(
        userConfirmedExport: true,
      );
      expect(result.hasExportedFile, isFalse);
      expect(result.exportedCount, 0);
    });

    test('4. Rejects export and capture without explicit consent', () async {
      final collector = LocalAudioCollector();
      expect(
        () => collector.prepareRecordingSession(consentGranted: false),
        throwsA(isA<ConsentRequiredFailure>()),
      );
      expect(
        () => exporter.exportConsentedDatasetToJsonl(
          userConfirmedExport: false,
        ),
        throwsA(isA<ConsentRequiredFailure>()),
      );
    });

    test('5. Cleans up file and keeps records unexported on failure', () async {
      repo.contributions.add(
        DatasetContribution(
          id: 3,
          sourceLang: 'en',
          targetLang: 'ar-SD',
          transcriptText: 'Hello',
          translatedText: 'مرحبا',
          consentGranted: true,
          consentTimestamp: '2026-11-28T00:00:00Z',
          exported: false,
          createdAt: DateTime.now(),
        ),
      );
      repo.failOnMarkExported = true;

      await expectLater(
        exporter.exportConsentedDatasetToJsonl(userConfirmedExport: true),
        throwsA(isA<AppFailure>()),
      );
      expect(repo.contributions.first.exported, isFalse);
      final exportDir = Directory('${tempDir.path}/kalamna_exports');
      if (await exportDir.exists()) {
        expect(await exportDir.list().toList(), isEmpty);
      }
    });
  });

  test('OfflineTranslationRouter throws Phase 0 stub error when unloaded', () {
    final router = OfflineTranslationRouter(LocalTranslationEngineStub());
    expect(
      () => router.routeTextTranslation(
        text: 'كيفنك',
        direction: const TranslationDirection(
          source: SupportedLanguage.sudaneseArabic,
          target: SupportedLanguage.english,
        ),
      ),
      throwsA(isA<NotImplementedInPhase0Failure>()),
    );
  });

  test('Editors validate empty inputs cleanly', () {
    final transcriptEditor = TranscriptionEditorService();
    expect(
      () => transcriptEditor.sanitizeTranscript('   '),
      throwsA(isA<AppFailure>()),
    );

    final translationEditor =
        TranslationEditorService(_InMemoryCorrectionRepository());
    expect(
      () => translationEditor.submitCorrection(
        translationId: 1,
        originalTranslation: 'Hello',
        correctedTranslation: '   ',
        approvedForTraining: false,
      ),
      throwsA(isA<AppFailure>()),
    );
  });
}
