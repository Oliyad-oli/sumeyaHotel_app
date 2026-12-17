import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';

class AuthenticationState {
  final AuthUser? user;
  final bool isInitialized;
  final bool isLoading;
  final bool hasAttemptedRestore;
  final String? error;

  const AuthenticationState({
    this.user,
    this.isInitialized = false,
    this.isLoading = false,
    this.hasAttemptedRestore = false,
    this.error,
  });

  AuthenticationState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isInitialized,
    bool? isLoading,
    bool? hasAttemptedRestore,
    String? error,
    bool clearError = false,
  }) {
    return AuthenticationState(
      user: clearUser ? null : user ?? this.user,
      isInitialized: isInitialized ?? this.isInitialized,
      isLoading: isLoading ?? this.isLoading,
      hasAttemptedRestore: hasAttemptedRestore ?? this.hasAttemptedRestore,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class AuthenticationNotifier extends Notifier<AuthenticationState> {
  @override
  AuthenticationState build() => const AuthenticationState(isInitialized: true);

  Future<void> initialize() async {
    if (state.hasAttemptedRestore) return;
    state = state.copyWith(hasAttemptedRestore: true, clearError: true);
    try {
      final repository = ref.read(authenticationRepositoryProvider);
      final user = await repository.restoreSession().timeout(
        const Duration(seconds: 2),
      );
      if (user != null) {
        state = state.copyWith(user: user, clearError: true);
      }
    } on TimeoutException {
      state = state.copyWith(
        error: 'Saved session restore timed out. Please sign in again.',
      );
    } on Exception {
      state = state.copyWith(
        error: 'Saved session is unavailable. Please sign in again.',
      );
    }
  }

  Future<AuthResult> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(authenticationRepositoryProvider)
        .login(email, password);
    state = state.copyWith(
      user: result.user,
      clearUser: result.user == null,
      isInitialized: true,
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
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
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(authenticationRepositoryProvider)
        .register(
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
    );
    return result;
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(authenticationRepositoryProvider)
        .resetPassword(email: email, newPassword: newPassword);
    state = state.copyWith(
      isLoading: false,
      error: result.error,
      clearError: result.error == null,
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
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref
        .read(authenticationRepositoryProvider)
        .updateProfile(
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
    );
    return result;
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await ref.read(authenticationRepositoryProvider).logout();
    state = const AuthenticationState(isInitialized: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authenticationProvider =
    NotifierProvider<AuthenticationNotifier, AuthenticationState>(
      AuthenticationNotifier.new,
    );

final authProvider = authenticationProvider;
