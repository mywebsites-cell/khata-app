import 'dart:developer' as developer;

class AppLogger {
  const AppLogger._();

  static void error({
    required String operation,
    required Object error,
    required StackTrace stackTrace,
    String? code,
  }) {
    final codeSuffix = code == null ? '' : ' code=$code';
    developer.log(
      'operation_failed operation=$operation error_type=${error.runtimeType}$codeSuffix',
      name: 'khata',
      level: 1000,
      stackTrace: stackTrace,
    );
  }
}
