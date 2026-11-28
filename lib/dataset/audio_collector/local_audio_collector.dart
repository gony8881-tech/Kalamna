import '../../core/errors/app_failures.dart';

/// جامع الصوت المحلي — لا يبدأ أو يخزن أي تسجيل دون موافقة صريحة من المستخدم
class LocalAudioCollector {
  Future<void> prepareRecordingSession({required bool consentGranted}) async {
    if (!consentGranted) {
      throw const ConsentRequiredFailure();
    }
    throw const NotImplementedInPhase0Failure('Local dataset audio capture');
  }
}
