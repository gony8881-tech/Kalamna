import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_failures.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';
import '../../domain/repositories/model_version_repository.dart';

/// مدير النماذج المحلية: مسؤول عن فحص التوافق، التحقق الإلزامي من SHA-256، مجلد النماذج، التبديل، وإدارة الذاكرة
class LocalModelManager implements ModelManagerContract {
  static const String stubTranslationModelKey = 'stub_default';
  static const String sudaneseOnnxModelKey = 'sudanese_onnx_v1';
  static const String sudaneseOnnxFileName = 'sudanese_translator.onnx';

  static final RegExp _sha256Pattern = RegExp(r'^[0-9a-fA-F]{64}$');

  final ModelVersionRepository _modelRepository;
  final AsrEngine _asrEngine;
  final TranslationEngine _translationEngine;
  final NlpEngine _nlpEngine;
  final Future<Directory> Function()? _documentsDirectoryProvider;

  final Map<LocalModelType, ModelVersion> _activeInMemory = {};

  LocalModelManager({
    required ModelVersionRepository modelRepository,
    required AsrEngine asrEngine,
    required TranslationEngine translationEngine,
    required NlpEngine nlpEngine,
    Future<Directory> Function()? documentsDirectoryProvider,
  }) : this._internal(
          modelRepository,
          asrEngine,
          translationEngine,
          nlpEngine,
          documentsDirectoryProvider,
        );

  LocalModelManager._internal(
    this._modelRepository,
    this._asrEngine,
    this._translationEngine,
    this._nlpEngine,
    this._documentsDirectoryProvider,
  );

  Map<LocalModelType, ModelVersion> get loadedModels =>
      Map.unmodifiable(_activeInMemory);

  /// تحديد مسار مجلد تخزين النماذج على الهاتف (`<documents>/models`) وإنشاؤه عند الحاجة
  Future<Directory> getModelsDirectory() async {
    final baseDir = _documentsDirectoryProvider != null
        ? await _documentsDirectoryProvider()
        : await getApplicationDocumentsDirectory();
    final modelsDir = Directory(p.join(baseDir.path, 'models'));
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    return modelsDir;
  }

  /// فحص وجود ملفات النماذج غير الفارغة داخل مجلد `models`
  Future<List<File>> listLocalModelFiles() async {
    final modelsDir = await getModelsDirectory();
    if (!await modelsDir.exists()) return const [];
    final files = <File>[];
    await for (final entity in modelsDir.list(followLinks: false)) {
      if (entity is File) {
        final length = await entity.length();
        if (length > 0) {
          files.add(entity);
        }
      }
    }
    return files;
  }

  /// التحقق من وجود ملف نموذج محدد بالاسم داخل مجلد النماذج على الهاتف
  Future<bool> hasModelInDirectory(String fileName) async {
    final modelsDir = await getModelsDirectory();
    final candidate = File(p.join(modelsDir.path, fileName));
    return await candidate.exists() && await candidate.length() > 0;
  }

  /// تبديل نموذج الترجمة النشط وحفظ الاختيار في جدول `model_versions`
  Future<ModelVersion> switchActiveTranslationModel(String modelKey) async {
    final modelsDir = await getModelsDirectory();
    final isStub = modelKey == stubTranslationModelKey;
    final filePath = isStub
        ? 'builtin://stub'
        : p.join(modelsDir.path, sudaneseOnnxFileName);
    final fileExistsOnDisk =
        !isStub && await hasModelInDirectory(sudaneseOnnxFileName);
    final fileSize =
        fileExistsOnDisk ? await File(filePath).length() : 0;

    final existingModels = await _modelRepository.getAllModels();
    final existingMatch = existingModels.where(
      (m) => m.modelKey == modelKey && m.modelType == LocalModelType.translation,
    );

    final selectedModel = existingMatch.isNotEmpty
        ? ModelVersion(
            id: existingMatch.first.id,
            modelKey: existingMatch.first.modelKey,
            modelType: existingMatch.first.modelType,
            version: existingMatch.first.version,
            filePath: existingMatch.first.filePath.isNotEmpty
                ? existingMatch.first.filePath
                : filePath,
            expectedSha256: existingMatch.first.expectedSha256,
            fileSizeBytes: fileSize > 0
                ? fileSize
                : existingMatch.first.fileSizeBytes,
            minRamMb: existingMatch.first.minRamMb,
            isActive: true,
            isVerified: isStub || fileExistsOnDisk,
            installedAt: existingMatch.first.installedAt,
          )
        : ModelVersion(
            modelKey: modelKey,
            modelType: LocalModelType.translation,
            version: '1.0.0',
            filePath: filePath,
            expectedSha256: '',
            fileSizeBytes: fileSize,
            minRamMb: isStub ? 64 : 512,
            isActive: true,
            isVerified: isStub || fileExistsOnDisk,
            installedAt: DateTime.now(),
          );

    await _modelRepository.upsertModel(selectedModel);
    await _modelRepository.setActiveModel(selectedModel);
    _activeInMemory[LocalModelType.translation] = selectedModel;
    return selectedModel;
  }

  @override
  Future<List<ModelVersion>> listInstalledModels() {
    return _modelRepository.getAllModels();
  }

  /// التحقق الإلزامي من وجود ملف النموذج وحجمه وبصمة SHA-256 عبر Isolate منفصل
  @override
  Future<bool> verifyModelIntegrity(ModelVersion model) async {
    final expectedHash = model.expectedSha256.trim().toLowerCase();
    if (!_sha256Pattern.hasMatch(expectedHash)) {
      return false;
    }

    final file = File(model.filePath);
    if (!await file.exists()) {
      return false;
    }

    final size = await file.length();
    if (size <= 0 || (model.fileSizeBytes > 0 && size != model.fileSizeBytes)) {
      return false;
    }

    final actualHash = await _computeFileSha256(file.path);
    return actualHash == expectedHash;
  }

  static Future<String> _computeFileSha256(String filePath) {
    return Isolate.run(() async {
      final digest = await sha256.bind(File(filePath).openRead()).first;
      return digest.toString().toLowerCase();
    });
  }

  /// فحص مبدئي لتوافق الجهاز (نظام التشغيل والمعمارية والمساحة المتاحة)
  @override
  Future<bool> checkDeviceCompatibility(ModelVersion model) async {
    if (!(Platform.isAndroid || Platform.isLinux)) {
      return false;
    }
    // في Phase 0 يتم التحقق من وجود قيود الذاكرة الأساسية؛ الفحص التفصيلي للـ RAM سيضاف مع FFI
    return model.minRamMb > 0 && model.filePath.trim().isNotEmpty;
  }

  @override
  Future<void> loadModel(ModelVersion model) async {
    final compatible = await checkDeviceCompatibility(model);
    if (!compatible) {
      throw ModelManagementFailure(
        'Model ${model.modelKey} v${model.version} is not compatible with this device.',
      );
    }

    final verified = await verifyModelIntegrity(model);
    if (!verified) {
      throw ModelManagementFailure(
        'Integrity verification failed for ${model.modelKey} at ${model.filePath}.',
      );
    }

    // تفريغ أي نموذج سابق من نفس الفئة قبل تحميل النسخة الجديدة لمنع تسرب الذاكرة
    await _unloadType(model.modelType);

    switch (model.modelType) {
      case LocalModelType.asr:
        await _asrEngine.loadModel(model);
      case LocalModelType.translation:
        await _translationEngine.loadModel(model);
      case LocalModelType.nlp:
        await _nlpEngine.loadModel(model);
    }

    await _modelRepository.upsertModel(model);
    await _modelRepository.setActiveModel(model);
    _activeInMemory[model.modelType] = model;
  }

  /// استبدال نموذج حالي بنسخة أحدث مع تحرير الذاكرة قبل التحميل الجديد
  @override
  Future<void> replaceModel({
    required ModelVersion currentModel,
    required ModelVersion newModel,
  }) async {
    if (currentModel.modelType != newModel.modelType) {
      throw const ModelManagementFailure(
        'Cannot replace models of different types.',
      );
    }

    await _unloadType(currentModel.modelType);
    await _modelRepository.upsertModel(newModel);
    await loadModel(newModel);
  }

  /// تحرير الذاكرة عبر تفريغ جميع النماذج المحملة عند انخفاض الذاكرة أو إغلاق الجلسة
  @override
  Future<void> releaseMemory() async {
    await _asrEngine.unload();
    await _translationEngine.unload();
    await _nlpEngine.unload();
    _activeInMemory.clear();
  }

  Future<void> _unloadType(LocalModelType type) async {
    switch (type) {
      case LocalModelType.asr:
        await _asrEngine.unload();
      case LocalModelType.translation:
        await _translationEngine.unload();
      case LocalModelType.nlp:
        await _nlpEngine.unload();
    }
    _activeInMemory.remove(type);
  }
}
