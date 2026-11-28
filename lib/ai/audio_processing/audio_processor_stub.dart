import 'dart:typed_data';

import '../../core/errors/app_failures.dart';
import '../../domain/interfaces/ai_pipeline_contracts.dart';

/// هيكل أولي لمعالجة الصوت (Phase 0 Stub — غير مفعّل بعد)
class AudioProcessorStub implements AudioProcessor {
  @override
  Future<Float32List> normalizePcm16KhzFromFile(String audioFilePath) {
    throw const NotImplementedInPhase0Failure('Audio PCM file normalization');
  }

  @override
  Future<Int16List> convertToPcm16(Uint8List rawAudioBytes) {
    throw const NotImplementedInPhase0Failure('Audio PCM16 conversion');
  }
}
