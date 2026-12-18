import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../../features/dashboard/presentation/app_home_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';

const Color kBrandColor = Color(0xFF0284C7);

/// Tells GoRouter to re-run its redirect logic when auth or settings change.
class _AuthRouterRefresh extends ChangeNotifier {
  _AuthRouterRefresh(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
    ref.listen<AppSettings>(appSettingsProvider, (_, __) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final settings = ref.read(appSettingsProvider);
      final location = state.matchedLocation;

      // Wait for the saved session to load before routing.
      if (auth.isLoading) {
        return location == '/splash' ? null : '/splash';
      }

      // Show the introduction once on first launch.
      final atOnboarding = location == '/onboarding';
      if (!settings.onboardingSeen) {
        return atOnboarding ? null : '/onboarding';
      }
      if (atOnboarding) {
        return auth.isAuthenticated ? '/' : '/login';
      }

      final atLogin = location == '/login';
      if (!auth.isAuthenticated) {
        return atLogin ? null : '/login';
      }
      if (atLogin || location == '/splash') return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(
          brandColor: kBrandColor,
          icon: Icons.apartment_rounded,
          title: 'SchoolSaaS Admin',
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(
          brandColor: kBrandColor,
          onFinish: () => context.go('/'),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => SharedLoginScreen(
          brandColor: kBrandColor,
          brandIcon: Icons.apartment_rounded,
          onLoginSuccess: () => context.go('/'),
        ),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const AppHomeScreen(brandColor: kBrandColor),
      ),
    ],
  );
});
