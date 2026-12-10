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

  /// Converts any [DioException] (timeout, offline, or backend error envelope)
  /// into a single predictable [ApiException].
  factory ApiException.fromDioException(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return const ApiException(
        code: 'NETWORK_ERROR',
        message:
            'Cannot reach DevPath server. Check your connection and try again.',
        isNetworkError: true,
      );
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final errorMap = data['error'] as Map<String, dynamic>;
      return ApiException(
        statusCode: e.response?.statusCode,
        code: (errorMap['code'] as String?) ?? 'UNKNOWN_ERROR',
        message: (errorMap['message'] as String?) ?? 'Something went wrong.',
        details: (errorMap['details'] as List<dynamic>?) ?? const [],
      );
    }

    return ApiException(
      statusCode: e.response?.statusCode,
      code: 'SERVER_ERROR',
      message: 'An unexpected server error occurred. Please try again.',
    );
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}

/// Shared helper that turns any caught error (usually [ApiException]) into a
/// clean, user-friendly string for UI banners and error views.
String apiErrorMessage(Object error) {
  if (error is ApiException) return error.message;
  return 'Something went wrong. Please try again.';
}
