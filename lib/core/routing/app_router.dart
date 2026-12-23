import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sumeya_hotel_app/core/routing/app_routes.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/features/home/presentation/screens/home_screen.dart';
import 'package:sumeya_hotel_app/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/screens/authentication_screen.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/screens/role_access_screen.dart';
import 'package:sumeya_hotel_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:sumeya_hotel_app/features/services/presentation/screens/services_screen.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/screens/restaurant_screen.dart';
import 'package:sumeya_hotel_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:sumeya_hotel_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/screens/rooms_screen.dart';
import 'package:sumeya_hotel_app/features/rooms/presentation/screens/room_details_screen.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/screens/booking_screen.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/screens/booking_history_screen.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/screens/booking_detail_screen.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:sumeya_hotel_app/features/cashier/presentation/screens/cashier_dashboard_screen.dart';
import 'package:sumeya_hotel_app/features/manager/presentation/screens/manager_dashboard_screen.dart';
import 'package:sumeya_hotel_app/features/contact/presentation/screens/contact_screen.dart';
import 'package:sumeya_hotel_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';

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

class _RouterRefreshNotifier extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier();
  ref.listen(authenticationProvider, (previous, next) => refresh.refresh());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authenticationProvider);
      final user = auth.user;
      final location = state.matchedLocation;
      final isAuthRoute = location == AppRoutes.auth || location == AppRoutes.login || location == AppRoutes.register || location == AppRoutes.resetPassword;
      final isPublicRoute = location == AppRoutes.splash || location == AppRoutes.onboarding || isAuthRoute || location == AppRoutes.home || location == AppRoutes.rooms || location.startsWith('/rooms/') || location == AppRoutes.services || location.startsWith('/services/') || location == AppRoutes.restaurant || location == AppRoutes.contact || location == AppRoutes.settings;

      // Allow splash/onboarding always.
      if (location == AppRoutes.splash || location == AppRoutes.onboarding) return null;

      // Protect role dashboards.
      if (location == AppRoutes.adminDashboard) {
        if (user == null) return AppRoutes.auth;
        if (user.role != AuthRole.admin) {
          return user.role == AuthRole.guest ? AppRoutes.home : AppRoutes.roleAccessPath(user.role.name);
        }
      }
      if (location == AppRoutes.cashierDashboard) {
        if (user == null) return AppRoutes.auth;
        if (user.role != AuthRole.cashier) {
          return user.role == AuthRole.guest ? AppRoutes.home : AppRoutes.roleAccessPath(user.role.name);
        }
      }
      if (location == AppRoutes.managerDashboard) {
        if (user == null) return AppRoutes.auth;
        if (user.role != AuthRole.manager) {
          return user.role == AuthRole.guest ? AppRoutes.home : AppRoutes.roleAccessPath(user.role.name);
        }
      }

      // Protect role-access pages.
      if (location.startsWith('/access/')) {
        if (user == null) return AppRoutes.auth;
        final requestedRole = location.split('/').last;
        if (user.role.name != requestedRole) {
          return user.role == AuthRole.guest ? AppRoutes.home : AppRoutes.roleAccessPath(user.role.name);
        }
      }

      // Protect authenticated customer/staff pages.
      final requiresAuth = location == AppRoutes.profile || location == AppRoutes.booking || location == AppRoutes.bookingHistory || location.startsWith('/bookings/') || location == AppRoutes.notifications;
      if (requiresAuth && user == null) return AppRoutes.auth;

      // If signed in, keep auth screens accessible only for account view; no forced redirect except role dashboards handled above.
      if (isAuthRoute && user != null) {
        // let AuthenticationScreen show signed-in account view
        return null;
      }

      // Public routes are allowed.
      if (isPublicRoute) return null;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.rooms,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const RoomsScreen()),
      ),
      GoRoute(
        path: AppRoutes.roomDetails,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: RoomDetailsScreen(categoryId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.booking,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: BookingScreen(categoryId: state.uri.queryParameters['categoryId']),
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingHistory,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const BookingHistoryScreen()),
      ),
      GoRoute(
        path: AppRoutes.bookingDetails,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: BookingDetailScreen(bookingId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const AuthenticationScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const AuthenticationScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const AuthenticationScreen(initialMode: AuthMode.register)),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.services,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const ServicesScreen()),
      ),
      GoRoute(
        path: AppRoutes.serviceDetails,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: ServiceDetailsScreen(serviceId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.restaurant,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const RestaurantScreen()),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const AuthenticationScreen(initialMode: AuthMode.reset)),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const NotificationsScreen()),
      ),
      GoRoute(
        path: AppRoutes.roleAccess,
        pageBuilder: (context, state) => _buildFadeSlidePage(
          state: state,
          child: RoleAccessScreen(roleName: state.pathParameters['role'] ?? 'guest'),
        ),
      ),
      GoRoute(
        path: AppRoutes.adminDashboard,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const AdminDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.cashierDashboard,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const CashierDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.managerDashboard,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const ManagerDashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.contact,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const ContactScreen()),
      ),
      GoRoute(
        path: AppRoutes.settings,
        pageBuilder: (context, state) => _buildFadeSlidePage(state: state, child: const SettingsScreen()),
      ),
    ],
  );
});
