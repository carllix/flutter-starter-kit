sealed class AppException implements Exception {
  const new();
}

final class OfflineException extends AppException {
  const new();
}

final class RequestTimeoutException extends AppException {
  const new();
}

final class UnauthorizedException extends AppException {
  const new();
}

final class RequestException extends AppException {
  const new({required this.statusCode, this.message});

  final int statusCode;
  final String? message;

  @override
  String toString() => 'RequestException($statusCode, $message)';
}

final class ServerException extends AppException {
  const new({required this.statusCode});

  final int statusCode;

  @override
  String toString() => 'ServerException($statusCode)';
}

final class UnknownException extends AppException {
  const new(this.cause);

  final Object? cause;

  @override
  String toString() => 'UnknownException($cause)';
}
