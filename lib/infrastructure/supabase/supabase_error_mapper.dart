import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';
import '../../core/logging/app_logger.dart';

class SupabaseErrorMapper {
  const SupabaseErrorMapper._();

  static AppException map(
    Object error, {
    required String operation,
    required String fallbackMessage,
    AppErrorCategory defaultCategory = AppErrorCategory.unexpected,
    StackTrace? stackTrace,
  }) {
    if (error is AppException) return error;

    final code = error is PostgrestException ? error.code : null;
    final category = _categoryFor(
      error,
      code: code,
      defaultCategory: defaultCategory,
    );
    final message =
        category == AppErrorCategory.authentication &&
            error is AuthException &&
            error.message.trim().isNotEmpty
        ? error.message
        : _safeMessage(category, fallbackMessage);

    AppLogger.error(
      operation: operation,
      error: error,
      stackTrace: stackTrace ?? StackTrace.current,
      code: code,
    );
    return AppException(category, message, code: code);
  }

  static Future<T> protect<T>({
    required String operation,
    required String fallbackMessage,
    required Future<T> Function() action,
    AppErrorCategory defaultCategory = AppErrorCategory.unexpected,
  }) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        map(
          error,
          operation: operation,
          fallbackMessage: fallbackMessage,
          defaultCategory: defaultCategory,
          stackTrace: stackTrace,
        ),
        stackTrace,
      );
    }
  }

  static Stream<T> protectStream<T>({
    required String operation,
    required String fallbackMessage,
    required Stream<T> stream,
    AppErrorCategory defaultCategory = AppErrorCategory.database,
  }) {
    return stream.transform(
      StreamTransformer<T, T>.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(
            map(
              error,
              operation: operation,
              fallbackMessage: fallbackMessage,
              defaultCategory: defaultCategory,
              stackTrace: stackTrace,
            ),
            stackTrace,
          );
        },
      ),
    );
  }

  static AppErrorCategory _categoryFor(
    Object error, {
    required String? code,
    required AppErrorCategory defaultCategory,
  }) {
    if (error is AuthRetryableFetchException) return AppErrorCategory.network;
    if (error is AuthException) return AppErrorCategory.authentication;
    if (error is SocketException ||
        error is TimeoutException ||
        error is HttpException ||
        error is ClientException) {
      return AppErrorCategory.network;
    }
    if (error is PostgrestException) {
      if (code == '42501') return AppErrorCategory.authorization;
      if (code == '23514' || code == 'P0001') {
        return AppErrorCategory.businessRule;
      }
      return AppErrorCategory.database;
    }
    return defaultCategory;
  }

  static String _safeMessage(
    AppErrorCategory category,
    String fallbackMessage,
  ) {
    return switch (category) {
      AppErrorCategory.authorization =>
        'You do not have permission to perform this action.',
      AppErrorCategory.network =>
        'Network connection failed. Check your connection and try again.',
      AppErrorCategory.businessRule =>
        'The request could not be completed because of a business rule.',
      AppErrorCategory.storage => 'The attachment could not be uploaded.',
      AppErrorCategory.authentication => fallbackMessage,
      AppErrorCategory.validation => fallbackMessage,
      AppErrorCategory.database => fallbackMessage,
      AppErrorCategory.unexpected => fallbackMessage,
    };
  }
}
