import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_provider.dart';

/// Pattern B Controller for SCR-01 (Login Form submission state).
///
/// Holds ONLY the form's submission status (`AsyncLoading` / `AsyncError` /
/// `AsyncData(null)`) so [LoginScreen] has zero `try / catch` logic and
/// [AuthController] stays focused solely on the global user session.
class LoginFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // Starts idle (`AsyncData(null)`): not loading, no error.
  }

  /// Submits login credentials to [AuthController] while tracking loading &
  /// error states inside Riverpod's [AsyncValue].
  Future<void> submit({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref
          .read(authControllerProvider.notifier)
          .login(email: email, password: password);
    });
  }
}

/// `.autoDispose` automatically resets this controller (clearing old error
/// messages) whenever the user leaves SCR-01.
final loginFormControllerProvider =
    AsyncNotifierProvider.autoDispose<LoginFormController, void>(
      LoginFormController.new,
    );
