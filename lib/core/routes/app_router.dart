import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../../features/dashboard/presentation/app_home_screen.dart';

const Color kBrandColor = Color(0xFF0284C7);

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: auth.isAuthenticated ? '/' : '/login',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      if (!auth.isAuthenticated && !loggingIn) return '/login';
      if (auth.isAuthenticated && loggingIn) return '/';
      return null;
    },
    routes: [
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
