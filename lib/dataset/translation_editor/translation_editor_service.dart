import '../../core/errors/app_failures.dart';
import '../../domain/entities/correction_record.dart';
import '../../domain/repositories/correction_repository.dart';

/// محرر الترجمات لحفظ تصحيحات المستخدم محلياً بعد التحقق من المدخلات
class TranslationEditorService {
  final CorrectionRepository _correctionRepository;

  const TranslationEditorService(this._correctionRepository);

  Future<int> submitCorrection({
    required int translationId,
    required String originalTranslation,
    required String correctedTranslation,
    String? notes,
    required bool approvedForTraining,
  }) {
    final cleanedCorrection = correctedTranslation.trim();
    if (cleanedCorrection.isEmpty) {
      throw const AppFailure(
        code: 'EMPTY_CORRECTION',
        message: 'Corrected translation cannot be empty.',
      );
    }

    final cleanedNotes = notes?.trim();
    return _correctionRepository.saveCorrection(
      CorrectionRecord(
        translationId: translationId,
        originalTranslation: originalTranslation,
        correctedTranslation: cleanedCorrection,
        notes: (cleanedNotes != null && cleanedNotes.isNotEmpty)
            ? cleanedNotes
            : null,
        approvedForTraining: approvedForTraining,
        createdAt: DateTime.now(),
      ),
    );
  }
}
