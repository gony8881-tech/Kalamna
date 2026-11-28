import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

import '../../core/errors/app_failures.dart';
import '../../domain/entities/model_version.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';
import '../../domain/repositories/model_version_repository.dart';

/// مدير النماذج المحلية: مسؤول عن فحص التوافق، التحقق الإلزامي من SHA-256، التبديل، وإدارة الذاكرة
class LocalModelManager implements ModelManagerContract {
  static final RegExp _sha256Pattern = RegExp(r'^[0-9a-fA-F]{64}$');

  final ModelVersionRepository _modelRepository;
  final AsrEngine _asrEngine;
  final TranslationEngine _translationEngine;
  final NlpEngine _nlpEngine;

  final Map<LocalModelType, ModelVersion> _activeInMemory = {};

  LocalModelManager({
    required ModelVersionRepository modelRepository,
    required AsrEngine asrEngine,
    required TranslationEngine translationEngine,
    required NlpEngine nlpEngine,
  }) : this._internal(modelRepository, asrEngine, translationEngine, nlpEngine);

  LocalModelManager._internal(
    this._modelRepository,
    this._asrEngine,
    this._translationEngine,
    this._nlpEngine,
  );

  Map<LocalModelType, ModelVersion> get loadedModels =>
      Map.unmodifiable(_activeInMemory);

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
