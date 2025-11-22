enum AppErrorType {
  network,
  authentication,
  authorization,
  validation,
  server,
  unknown,
}

class AppError {
  final AppErrorType type;
  final String message;
  final int? statusCode;
  final dynamic originalError;
  
  AppError({
    required this.type,
    required this.message,
    this.statusCode,
    this.originalError,
  });
  
  @override
  String toString() => message;
}

