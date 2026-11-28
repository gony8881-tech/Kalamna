import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/errors/app_failures.dart';
import '../../domain/repositories/dataset_repository.dart';

/// نتيجة عملية تصدير البيانات المحلية لعرض حالة واضحة للمستخدم
class DatasetExportResult {
  final File? file;
  final int exportedCount;
  final String message;

  const DatasetExportResult({
    this.file,
    required this.exportedCount,
    required this.message,
  });

  bool get hasExportedFile => file != null && exportedCount > 0;
}

/// مُصدِّر مجموعة البيانات بصيغة JSONL محلياً فقط للسجلات غير المصدَّرة الحاصلة على موافقة صريحة
class LocalDatasetExporter {
  final DatasetRepository _datasetRepository;
  final Future<Directory> Function() _exportRootProvider;

  LocalDatasetExporter(
    this._datasetRepository, {
    Future<Directory> Function()? exportRootProvider,
  }) : _exportRootProvider =
            exportRootProvider ?? getApplicationDocumentsDirectory;

  Future<DatasetExportResult> exportConsentedDatasetToJsonl({
    required bool userConfirmedExport,
  }) async {
    if (!userConfirmedExport) {
      throw const ConsentRequiredFailure();
    }

    final records = await _datasetRepository.getPendingConsentedContributions();
    final pendingConsented =
        records.where((r) => r.consentGranted && !r.exported).toList();
    if (pendingConsented.isEmpty) {
      return const DatasetExportResult(
        exportedCount: 0,
        message: 'لا توجد سجلات جديدة مؤهلة للتصدير حالياً.',
      );
    }

    final rootDir = await _exportRootProvider();
    final exportDir = Directory(p.join(rootDir.path, 'kalamna_exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final finalFile = File(
      p.join(exportDir.path, 'kalamna_dataset_$timestamp.jsonl'),
    );
    final tempFile = File('${finalFile.path}.tmp');

    final buffer = StringBuffer();
    final exportedIds = <int>[];
    for (final item in pendingConsented) {
      buffer.writeln(
        jsonEncode({
          'source_lang': item.sourceLang,
          'target_lang': item.targetLang,
          'transcript': item.transcriptText,
          'translation': item.translatedText,
          'audio_file_path': item.audioFilePath,
          'consent_timestamp': item.consentTimestamp,
        }),
      );
      if (item.id != null) {
        exportedIds.add(item.id!);
      }
    }

    try {
      // الكتابة إلى ملف مؤقت ثم إعادة التسمية الذرية قبل تعليم السجلات كمصدّرة
      await tempFile.writeAsString(buffer.toString(), flush: true);
      await tempFile.rename(finalFile.path);
      await _datasetRepository.markAsExported(exportedIds);

      return DatasetExportResult(
        file: finalFile,
        exportedCount: pendingConsented.length,
        message: 'تم تصدير ${pendingConsented.length} سجل محلياً بنجاح.',
      );
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      if (await finalFile.exists()) {
        await finalFile.delete();
      }
      throw AppFailure(
        code: 'EXPORT_FAILED',
        message: 'فشل تصدير البيانات دون تعديل حالة السجلات: $e',
      );
    }
  }
}
