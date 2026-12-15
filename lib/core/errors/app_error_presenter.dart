import '../logging/app_logger.dart';
import 'app_exception.dart';

class AppErrorPresenter {
  const AppErrorPresenter._();

  static String messageFor(
    Object error, {
    required String operation,
    required String fallbackMessage,
    StackTrace? stackTrace,
  }) {
    if (error is AppException) return error.message;

    AppLogger.error(
      operation: operation,
      error: error,
      stackTrace: stackTrace ?? StackTrace.current,
    );
    return fallbackMessage;
  }
}
