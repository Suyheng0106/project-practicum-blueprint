import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/auth_user.dart';

/// Repository responsible for calling DevPath's Auth endpoints:
/// - EP-02: `POST /api/v1/auth/register`
/// - EP-03: `POST /api/v1/auth/login`
/// - EP-04: `GET  /api/v1/auth/me`
///
/// Screens never call Dio directly—they go through a Controller -> Repository.
class AuthRepository {
  const AuthRepository(this._dio);

  final Dio _dio;

  /// EP-02: Creates a new CANDIDATE account on the backend.
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.register,
        data: {
          'email': email.trim(),
          'password': password,
          'role': 'CANDIDATE',
        },
      );
      return AuthUser.fromJson(response.data!);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// EP-03: Logs in with email & password and returns `{ token, user }`.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.login,
        data: {'email': email.trim(), 'password': password},
      );
      return AuthResponse.fromJson(response.data!);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }

  /// EP-04: Verifies the stored JWT token and returns the logged-in user.
  /// (Our Dio interceptor automatically attaches `Authorization: Bearer <token>`.)
  Future<AuthUser> getCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.me);
      return AuthUser.fromJson(response.data!);
    } on DioException catch (e) {
      throw toApiException(e);
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider); // Riverpod injects Dio automatically!
  return AuthRepository(dio);
});
