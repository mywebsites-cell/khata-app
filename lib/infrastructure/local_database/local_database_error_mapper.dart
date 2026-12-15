import 'dart:async';

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';

class LocalDatabaseErrorMapper {
  const LocalDatabaseErrorMapper._();

  static Future<T> protect<T>({
    required String operation,
    required String fallbackMessage,
    required Future<T> Function() action,
  }) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      AppLogger.error(
        operation: operation,
        error: error,
        stackTrace: stackTrace,
      );
      throw AppException(AppErrorCategory.database, fallbackMessage);
    }
  }

  static Stream<T> protectStream<T>({
    required String operation,
    required String fallbackMessage,
    required Stream<T> stream,
  }) {
    return stream.transform(
      StreamTransformer<T, T>.fromHandlers(
        handleError: (error, stackTrace, sink) {
          if (error is AppException) {
            sink.addError(error, stackTrace);
            return;
          }
          AppLogger.error(
            operation: operation,
            error: error,
            stackTrace: stackTrace,
          );
          sink.addError(
            AppException(AppErrorCategory.database, fallbackMessage),
            stackTrace,
          );
        },
      ),
    );
  }
}
