import '../../core/errors/app_failures.dart';

/// محرر النصوص المفرغة لتحسين جودة النصوص الصوتية قبل إضافتها لمجموعة التدريب
class TranscriptionEditorService {
  String sanitizeTranscript(String input) {
    final normalized = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.isEmpty) {
      throw const AppFailure(
        code: 'EMPTY_TRANSCRIPT',
        message: 'Transcript cannot be empty.',
      );
    }
    return normalized;
  }
}
