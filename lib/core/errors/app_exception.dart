enum AppErrorCategory {
  authentication,
  authorization,
  validation,
  database,
  network,
  storage,
  businessRule,
  unexpected,
}

class AppException implements Exception {
  const AppException(this.category, this.message, {this.code});

  final AppErrorCategory category;
  final String message;
  final String? code;

  @override
  String toString() => message;
}
