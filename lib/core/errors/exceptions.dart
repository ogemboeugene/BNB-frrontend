/// Custom exception classes for API error handling
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class NetworkException extends ApiException {
  const NetworkException({
    String message = 'Network connection failed',
    int? statusCode,
    dynamic data,
  }) : super(message: message, statusCode: statusCode, data: data);
}

class ServerException extends ApiException {
  const ServerException({
    String message = 'Server error occurred',
    int? statusCode,
    dynamic data,
  }) : super(message: message, statusCode: statusCode, data: data);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    String message = 'Unauthorized access',
    int? statusCode = 401,
    dynamic data,
  }) : super(message: message, statusCode: statusCode, data: data);
}

class ValidationException extends ApiException {
  final Map<String, List<String>>? errors;

  const ValidationException({
    String message = 'Validation failed',
    int? statusCode = 422,
    dynamic data,
    this.errors,
  }) : super(message: message, statusCode: statusCode, data: data);
}

class NotFoundException extends ApiException {
  const NotFoundException({
    String message = 'Resource not found',
    int? statusCode = 404,
    dynamic data,
  }) : super(message: message, statusCode: statusCode, data: data);
}

class TimeoutException extends ApiException {
  const TimeoutException({
    String message = 'Request timeout',
    int? statusCode,
    dynamic data,
  }) : super(message: message, statusCode: statusCode, data: data);
}