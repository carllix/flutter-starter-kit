import 'package:dio/dio.dart';
import 'package:flutter_starter_kit/core/error/app_exception.dart';
import 'package:flutter_starter_kit/core/network/dio_exception_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final options = RequestOptions(path: '/items');

  AppException mapType(DioExceptionType type) =>
      DioException(requestOptions: options, type: type).toAppException();

  AppException mapResponse(int? statusCode, [Object? data]) => DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
  ).toAppException();

  group('toAppException', () {
    test('maps a connection error to OfflineException', () {
      expect(
        mapType(DioExceptionType.connectionError),
        isA<OfflineException>(),
      );
    });

    test('maps every timeout to RequestTimeoutException', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
      ]) {
        expect(mapType(type), isA<RequestTimeoutException>());
      }
    });

    test('maps an unauthorized response to UnauthorizedException', () {
      expect(mapResponse(401), isA<UnauthorizedException>());
    });

    test('maps a server error to ServerException', () {
      expect(
        mapResponse(503),
        isA<ServerException>().having((e) => e.statusCode, 'statusCode', 503),
      );
    });

    test('maps a client error with the message from the response', () {
      expect(
        mapResponse(422, {'message': 'Name is required'}),
        isA<RequestException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.message, 'message', 'Name is required'),
      );
    });

    test('leaves the message empty when the body has another shape', () {
      for (final data in [
        null,
        'Not found',
        <String, Object?>{'message': 1},
      ]) {
        expect(
          mapResponse(404, data),
          isA<RequestException>().having((e) => e.message, 'message', isNull),
        );
      }
    });

    test('maps everything else to UnknownException', () {
      expect(mapType(DioExceptionType.unknown), isA<UnknownException>());
      expect(mapType(DioExceptionType.cancel), isA<UnknownException>());
      expect(mapResponse(null), isA<UnknownException>());
    });
  });
}
