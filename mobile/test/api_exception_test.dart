import 'package:devpath_mobile/core/network/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dummyRequest = RequestOptions(path: '/jobs');

  group('ApiException.fromDioException', () {
    test('maps connection timeout to NETWORK_ERROR with isNetworkError=true', () {
      final dioError = DioException(
        requestOptions: dummyRequest,
        type: DioExceptionType.connectionTimeout,
      );

      final result = ApiException.fromDioException(dioError);

      expect(result.code, 'NETWORK_ERROR');
      expect(result.isNetworkError, isTrue);
      expect(result.statusCode, isNull);
    });

    test('maps connectionError (offline) to NETWORK_ERROR', () {
      final dioError = DioException(
        requestOptions: dummyRequest,
        type: DioExceptionType.connectionError,
      );

      final result = ApiException.fromDioException(dioError);

      expect(result.code, 'NETWORK_ERROR');
      expect(result.isNetworkError, isTrue);
    });

    test('parses backend 400 VALIDATION_ERROR envelope with details', () {
      final dioError = DioException(
        requestOptions: dummyRequest,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: dummyRequest,
          statusCode: 400,
          data: {
            'error': {
              'code': 'VALIDATION_ERROR',
              'message': 'Please select at least one skill.',
              'details': ['skillIds must not be empty'],
            },
          },
        ),
      );

      final result = ApiException.fromDioException(dioError);

      expect(result.statusCode, 400);
      expect(result.code, 'VALIDATION_ERROR');
      expect(result.message, 'Please select at least one skill.');
      expect(result.details, ['skillIds must not be empty']);
      expect(result.isNetworkError, isFalse);
    });

    test('parses backend 409 CONFLICT envelope (e.g. duplicate apply)', () {
      final dioError = DioException(
        requestOptions: dummyRequest,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: dummyRequest,
          statusCode: 409,
          data: {
            'error': {
              'code': 'CONFLICT',
              'message': 'You have already applied for this job listing.',
              'details': [],
            },
          },
        ),
      );

      final result = ApiException.fromDioException(dioError);

      expect(result.statusCode, 409);
      expect(result.code, 'CONFLICT');
      expect(
        result.message,
        'You have already applied for this job listing.',
      );
    });

    test('falls back cleanly when server returns non-JSON 500 error', () {
      final dioError = DioException(
        requestOptions: dummyRequest,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: dummyRequest,
          statusCode: 500,
          data: '<html>500 Internal Server Error</html>',
        ),
      );

      final result = ApiException.fromDioException(dioError);

      expect(result.statusCode, 500);
      expect(result.code, 'SERVER_ERROR');
      expect(result.isNetworkError, isFalse);
    });
  });
}
