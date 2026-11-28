/// أنواع الأخطاء الأساسية في نظام كلامنا
class AppFailure implements Exception {
  final String code;
  final String message;

  const AppFailure({required this.code, required this.message});

  @override
  String toString() => '[$code] $message';
}

class DatabaseFailure extends AppFailure {
  const DatabaseFailure(String message)
      : super(code: 'DB_ERROR', message: message);
}

class ModelManagementFailure extends AppFailure {
  const ModelManagementFailure(String message)
      : super(code: 'MODEL_ERROR', message: message);
}

class ConsentRequiredFailure extends AppFailure {
  const ConsentRequiredFailure()
      : super(
          code: 'CONSENT_REQUIRED',
          message: 'Explicit user consent is required before saving or exporting dataset contributions.',
        );
}

class NotImplementedInPhase0Failure extends AppFailure {
  const NotImplementedInPhase0Failure(String feature)
      : super(
          code: 'PHASE_0_STUB',
          message: '$feature is scheduled for a future phase and is not active in Phase 0.',
        );
}
