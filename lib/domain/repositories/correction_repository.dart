import '../entities/correction_record.dart';

abstract interface class CorrectionRepository {
  Future<int> saveCorrection(CorrectionRecord correction);
  Future<List<CorrectionRecord>> getCorrectionsForTranslation(int translationId);
}
