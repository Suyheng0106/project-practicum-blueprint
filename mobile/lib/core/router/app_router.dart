import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../theme/app_colors.dart';

/// Bridges Riverpod's [authControllerProvider] to GoRouter's `refreshListenable`
/// so route guards re-evaluate automatically on login, logout, or HTTP 401.
class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(Ref ref) {
    _sub = ref.listen(authControllerProvider, (_, __) {
      notifyListeners();
    });
  }

  late final ProviderSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.close();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _AuthRouterRefresh(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      // 1. While restoring JWT from Keychain on startup, stay on /splash.
      if (authState.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      final isLoggedIn = authState.asData?.value != null;
      final isPublicAuthRoute = location == '/login' || location == '/register';

      // 2. Not logged in -> protect all app routes by redirecting to SCR-01.
      if (!isLoggedIn) {
        return isPublicAuthRoute ? null : '/login';
      }

      // 3. Logged in -> leave /splash or /login and enter the authenticated app.
      if (location == '/splash' || location == '/login') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const _RegisterPlaceholderScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const _AuthenticatedHomePlaceholder(),
      ),
    ],
  );
});

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: CircularProgressIndicator(color: AppColors.accentSky),
      ),
    );
  }
}

/// Temporary placeholder until we build SCR-02 in the next micro-step.
class _RegisterPlaceholderScreen extends StatelessWidget {
  const _RegisterPlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account (SCR-02 next)')),
      body: const Center(
        child: Text('SCR-02 Registration & Skills Picker coming next!'),
      ),
    );
  }
}

/// Temporary authenticated landing screen proving EP-03 + Keychain + GoRouter
/// work end-to-end. Replaced by the 4-tab floating Bottom Nav in Step B4.
class _AuthenticatedHomePlaceholder extends ConsumerWidget {
  const _AuthenticatedHomePlaceholder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Signed in!', style: textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Email: ${user?.email ?? "-"}\nRole: ${user?.role ?? "-"}',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              const Text(
                'Your JWT is saved in iOS Keychain. Try hot-restarting the app—'
                'EP-04 (/auth/me) will restore your session automatically!',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 28),
              OutlinedButton(
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).logout(),
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
