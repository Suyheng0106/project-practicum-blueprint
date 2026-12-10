import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../models/auth_user.dart';

/// Holds the global authentication session for DevPath Mobile.
///
/// State values:
/// - `AsyncLoading()`  -> Checking stored JWT on app startup
/// - `AsyncData(null)` -> Logged out (GoRouter redirects to SCR-01 Login)
/// - `AsyncData(user)` -> Logged in as a verified CANDIDATE
class AuthController extends AsyncNotifier<AuthUser?> {
  StreamSubscription<void>? _unauthorizedSub;

  @override
  Future<AuthUser?> build() async {
    // Listen for any HTTP 401 from our Dio interceptor (Phase 6.1 Rule #5).
    final unauthorizedStream = ref.read(unauthorizedControllerProvider).stream;
    _unauthorizedSub?.cancel();
    _unauthorizedSub = unauthorizedStream.listen((_) {
      state = const AsyncData(null);
    });
    ref.onDispose(() => _unauthorizedSub?.cancel());

    // Run Keychain/session check in parallel with a 3.5s minimum display
    // window so the signature match-ring splash completes smoothly.
    final results = await Future.wait<dynamic>([
      _restoreSession(),
      Future<void>.delayed(const Duration(milliseconds: 3500)),
    ]);
    return results.first as AuthUser?;
  }

  Future<AuthUser?> _restoreSession() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final user = await ref.read(authRepositoryProvider).getCurrentUser();
      if (!user.isCandidate) {
        await tokenStorage.clearToken();
        return null;
      }
      return user;
    } on ApiException {
      await tokenStorage.clearToken();
      return null;
    }
  }

  /// Signs in via EP-03, enforces the CANDIDATE role, saves JWT to Keychain,
  /// and updates global auth state.
  Future<void> login({required String email, required String password}) async {
    final repo = ref.read(authRepositoryProvider);
    final response = await repo.login(email: email, password: password);

    if (!response.user.isCandidate) {
      throw const ApiException(
        statusCode: 403,
        code: 'FORBIDDEN',
        message: "Employer accounts must sign in on the DevPath Web Portal.",
      );
    }
    //Saves the JWT securely inside the iOS Keychain
    await ref.read(tokenStorageProvider).saveToken(response.token);
    //Updates Riverpod's global auth state from null to the logged-in AuthUser
    state = AsyncData(response.user);
  }

  /// Registers a new CANDIDATE via EP-02, then immediately signs in via EP-03
  /// so the user receives a valid JWT before entering SCR-02 (Skills Picker).
  Future<void> registerAndLogin({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    await repo.register(email: email, password: password);
    await login(email: email, password: password);
  }

  /// Clears the JWT from secure storage and logs the user out.
  Future<void> logout() async {
    await ref.read(tokenStorageProvider).clearToken();
    state = const AsyncData(null);
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(
  AuthController.new,
);
