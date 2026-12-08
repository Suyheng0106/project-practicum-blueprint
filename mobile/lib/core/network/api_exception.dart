import 'package:dio/dio.dart';

/// Unified client error type for DevPath Mobile.
///
/// Phase 6.1 Rule #4: Converts the backend's unified JSON error envelope
///   `{ "error": { "code": "...", "message": "...", "details": [...] } }`
/// AND network/timeout errors into one predictable exception that every screen
/// and Riverpod AsyncValue can display cleanly.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
    this.details = const [],
    this.isNetworkError = false,
  });

  final int? statusCode;
  final String code;
  final String message;
  final List<dynamic> details;
  final bool isNetworkError;

  /// ==========================================================================
  /// YOUR CODING EXERCISE (Step B2 — Pure Dart Logic, No UI!)
  /// ==========================================================================
  /// Implement `fromDioException(DioException e)` to handle 3 cases:
  ///
  /// Case 1 — Network / Timeout errors:
  ///   If `e.type` is one of:
  ///     - `DioExceptionType.connectionTimeout`
  ///     - `DioExceptionType.sendTimeout`
  ///     - `DioExceptionType.receiveTimeout`
  ///     - `DioExceptionType.connectionError`
  ///   Return an `ApiException` with:
  ///     - `code: 'NETWORK_ERROR'`
  ///     - `message: 'Cannot reach DevPath server. Check your connection and try again.'`
  ///     - `isNetworkError: true`
  ///
  /// Case 2 — Backend JSON Error Envelope (`{"error": {"code", "message", "details"}}`):
  ///   Read `final data = e.response?.data;`
  ///   If `data is Map<String, dynamic>` and `data['error'] is Map<String, dynamic>`:
  ///     Extract `errorMap = data['error'] as Map<String, dynamic>` and return:
  ///     - `statusCode: e.response?.statusCode`
  ///     - `code: (errorMap['code'] as String?) ?? 'UNKNOWN_ERROR'`
  ///     - `message: (errorMap['message'] as String?) ?? 'Something went wrong.'`
  ///     - `details: (errorMap['details'] as List<dynamic>?) ?? const []`
  ///
  /// Case 3 — Fallback (e.g., 500 HTML/plain-text error or unexpected shape):
  ///   Return an `ApiException` with:
  ///     - `statusCode: e.response?.statusCode`
  ///     - `code: 'SERVER_ERROR'`
  ///     - `message: 'An unexpected server error occurred. Please try again.'`
  /// ==========================================================================
  factory ApiException.fromDioException(DioException e) {
    // TODO(exercise-B2): Implement Cases 1, 2, and 3 above.
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const ApiException(
        code: 'NETWORK_ERROR',
        message:
            "Cannot reach DevPath server. Check your connection and try again.",
        isNetworkError: true,
      );
    }

    // Run `cd mobile && flutter test test/api_exception_test.dart` to verify!
    return ApiException(
      statusCode: e.response?.statusCode,
      code: 'SERVER_ERROR',
      message: 'An unexpected server error occurred. Please try again.',
    );
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
