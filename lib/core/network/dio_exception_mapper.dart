import 'package:dio/dio.dart';
import 'package:flutter_starter_kit/core/error/app_exception.dart';

extension DioExceptionMapper on DioException {
  AppException toAppException() => switch (type) {
    DioExceptionType.connectionError => const OfflineException(),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const RequestTimeoutException(),
    DioExceptionType.badResponse => _fromResponse(),
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => UnknownException(error ?? this),
  };

  AppException _fromResponse() {
    final statusCode = response?.statusCode;
    return switch (statusCode) {
      null => UnknownException(this),
      401 => const UnauthorizedException(),
      >= 500 => ServerException(statusCode: statusCode),
      _ => RequestException(statusCode: statusCode, message: _message()),
    };
  }

  String? _message() => switch (response?.data) {
    {'message': final String message} => message,
    _ => null,
  };
}
