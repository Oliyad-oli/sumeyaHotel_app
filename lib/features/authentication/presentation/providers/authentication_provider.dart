import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';
import 'package:sumeya_hotel_app/features/admin/presentation/providers/admin_provider.dart';
import 'package:sumeya_hotel_app/features/bookings/presentation/providers/bookings_provider.dart';
import 'package:sumeya_hotel_app/features/cashier/presentation/providers/cashier_provider.dart';
import 'package:sumeya_hotel_app/features/manager/presentation/providers/manager_provider.dart';
import 'package:sumeya_hotel_app/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:sumeya_hotel_app/features/profile/presentation/providers/profile_provider.dart';
import 'package:sumeya_hotel_app/features/restaurant/presentation/providers/restaurant_provider.dart';
import 'package:sumeya_hotel_app/features/services/presentation/providers/services_provider.dart';

class AuthenticationState {
  final AuthUser? user;
  final bool isInitialized;
  final bool isLoading;
  final bool hasAttemptedRestore;
  final String? error;
  final String? message;

  const AuthenticationState({
    this.user,
    this.isInitialized = false,
    this.isLoading = false,
    this.hasAttemptedRestore = false,
    this.error,
    this.message,
  });

  AuthenticationState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isInitialized,
    bool? isLoading,
    bool? hasAttemptedRestore,
    String? error,
    bool clearError = false,
    String? message,
    bool clearMessage = false,
  }) {
    return AuthenticationState(
      user: clearUser ? null : user ?? this.user,
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      hasAttemptedRestore: hasAttemptedRestore ?? this.hasAttemptedRestore,
      error: clearError ? null : error ?? this.error,
      message: clearMessage ? null : message ?? this.message,
    );
  }
}

class AuthenticationNotifier extends Notifier<AuthenticationState> {
  @override
  AuthenticationState build() => const AuthenticationState(isInitialized: true);

  Future<void> initialize() async {
    if (state.hasAttemptedRestore) return;
    state = state.copyWith(hasAttemptedRestore: true, clearError: true, clearMessage: true);
    try {
      final repository = ref.read(authenticationRepositoryProvider);
      final user = await repository.restoreSession().timeout(
        const Duration(seconds: 6),
      );
      if (user != null) {
        state = state.copyWith(user: user, clearError: true);
      }
    } on TimeoutException {
      state = state.copyWith(
        error: 'Session restore timed out. Please sign in again.',
      );
    } on Exception {
      state = state.copyWith(
        error: 'Saved session is unavailable. Please sign in again.',
      );
    }
  }

  Future<AuthResult> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true, clearMessage: true);
    final result = await ref.read(authenticationRepositoryProvider).login(email, password);
    state = state.copyWith(
      user: result.user,
      clearUser: result.user == null,
      isInitialized: true,
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
      message: result.message,
      clearMessage: result.message == null,
    );
    return result;
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String nationality,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true, clearMessage: true);
    final result = await ref.read(authenticationRepositoryProvider).register(
      name: name,
      email: email,
      phone: phone,
      nationality: nationality,
      password: password,
    );
    state = state.copyWith(
      user: result.user,
      clearUser: result.user == null,
      isInitialized: true,
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
      message: result.message,
      clearMessage: result.message == null,
    );
    return result;
  }

  Future<AuthResult> resetPassword({required String email}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearMessage: true);
    final result = await ref.read(authenticationRepositoryProvider).resetPassword(email: email);
    state = state.copyWith(
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
      message: result.message,
      clearMessage: result.message == null,
    );
    return result;
  }

  Future<AuthResult> updateProfile({
    required String name,
    required String phone,
    required String nationality,
  }) async {
    final currentUser = state.user;
    if (currentUser == null) {
      return const AuthResult(error: 'Please sign in to update your profile.');
    }
    state = state.copyWith(isLoading: true, clearError: true, clearMessage: true);
    final result = await ref.read(authenticationRepositoryProvider).updateProfile(
      userId: currentUser.id,
      name: name,
      phone: phone,
      nationality: nationality,
    );
    state = state.copyWith(
      user: result.user,
      clearUser: result.user == null,
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
      message: result.message,
      clearMessage: result.message == null,
    );
    return result;
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true, clearMessage: true);
    await ref.read(authenticationRepositoryProvider).logout();
    _invalidateUserScopedState();
    state = const AuthenticationState(isInitialized: true);
  }

  void _invalidateUserScopedState() {
    // Clear sensitive in-memory state after sign-out.
    ref.invalidate(bookingsProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(servicesProvider);
    ref.invalidate(restaurantProvider);
    ref.invalidate(profilePreferencesProvider);
    ref.invalidate(adminProvider);
    ref.invalidate(cashierProvider);
    ref.invalidate(managerProvider);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearMessage() {
    state = state.copyWith(clearMessage: true);
  }
}

final authenticationProvider =
    NotifierProvider<AuthenticationNotifier, AuthenticationState>(
      AuthenticationNotifier.new,
    );

final authProvider = authenticationProvider;
