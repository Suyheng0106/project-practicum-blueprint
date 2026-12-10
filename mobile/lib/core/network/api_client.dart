import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';

/// Broadcasts an event whenever a protected API request receives HTTP 401.
///
/// `AuthController` (Step B3) listens to this stream to reset auth state and
/// let GoRouter redirect the user back to SCR-01 (Login).
final unauthorizedControllerProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

/// Centralized Dio HTTP client implementing all 6 Phase 6.1 API Service Layer rules:
/// 1. Base URL from `.env` (`Env.apiV1Url`)
/// 2. Automatically attaches `Authorization: Bearer <token>` from `TokenStorage`
/// 3. Applies 10-second connect/send/receive timeouts
/// 4. Converts errors into `ApiException`
/// 5. On HTTP 401 (except `/auth/login`), clears stored token & emits logout event
/// 6. Zero secrets stored in client code
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  final unauthorizedController = ref.read(unauthorizedControllerProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: Env.apiV1Url,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenStorage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final requestPath = error.requestOptions.path;
        final isLoginRoute = requestPath.contains(ApiEndpoints.login);

        // Phase 6.1 Rule #5: On 401 from any request except login, log out.
        if (statusCode == 401 && !isLoginRoute) {
          await tokenStorage.clearToken();
          unauthorizedController.add(null);
        }

        final apiException = ApiException.fromDioException(error);
        handler.next(error.copyWith(error: apiException));
      },
    ),
  );

  return dio;
});

/// Helper used by repositories to unwrap Dio errors cleanly into [ApiException].
ApiException toApiException(Object error) {
  if (error is ApiException) return error;
  if (error is DioException) {
    if (error.error is ApiException) {
      return error.error as ApiException;
    }
    return ApiException.fromDioException(error);
  }
  return ApiException(
    code: 'UNKNOWN_ERROR',
    message: error.toString(),
  );
}
