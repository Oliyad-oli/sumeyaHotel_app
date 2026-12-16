import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/features/home_placeholder/presentation/screens/module_two_placeholder_screen.dart';
import 'package:sumeya_hotel_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:sumeya_hotel_app/features/splash/presentation/screens/splash_screen.dart';

CustomTransitionPage<void> _buildFadeSlidePage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.03, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.homePlaceholder,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: const ModuleTwoPlaceholderScreen(),
        ),
      ),
    ],
  );
});
