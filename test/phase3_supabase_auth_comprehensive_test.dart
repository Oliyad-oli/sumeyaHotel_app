import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/config/supabase_config.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';

void main() {
  group('Phase 3: Supabase Initialization & Authentication Tests', () {
    test('SupabaseService URL normalization handles trailing slashes and /rest/v1', () {
      expect(
        SupabaseService.normalizeUrl('https://myproject.supabase.co/'),
        'https://myproject.supabase.co',
      );
      expect(
        SupabaseService.normalizeUrl('https://myproject.supabase.co/rest/v1/'),
        'https://myproject.supabase.co',
      );
      expect(
        SupabaseService.normalizeUrl('  https://myproject.supabase.co  '),
        'https://myproject.supabase.co',
      );
    });

    test('SupabaseConfig correctly reports configuration status', () {
      // By default without --dart-define in test environment
      expect(SupabaseConfig.isConfigured, isFalse);
      expect(SupabaseConfig.missingMessage, contains('SUPABASE_URL'));
    });

    test('AuthRole parsing correctly identifies all four roles', () {
      expect(AuthRoleX.fromString('guest'), AuthRole.guest);
      expect(AuthRoleX.fromString('ADMIN'), AuthRole.admin);
      expect(AuthRoleX.fromString('cashier'), AuthRole.cashier);
      expect(AuthRoleX.fromString('MANAGER'), AuthRole.manager);
      expect(AuthRoleX.fromString('unknown'), AuthRole.guest);

      expect(AuthRole.guest.label, 'Guest');
      expect(AuthRole.admin.label, 'Admin');
      expect(AuthRole.cashier.label, 'Cashier');
      expect(AuthRole.manager.label, 'Manager');
    });

    test('AuthenticationProvider handles successful login and populates profile', () async {
      final fakeUser = const AuthUser(
        id: 'user-admin-1',
        name: 'Admin User',
        email: 'admin@sumeyahotel.com',
        phone: '+251911223344',
        nationality: 'Ethiopia',
        role: AuthRole.admin,
      );

      final container = ProviderContainer(overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _MockAuthRepository(
            loginResult: AuthResult(user: fakeUser),
          ),
        ),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(authenticationProvider.notifier);
      final result = await notifier.login('admin@sumeyahotel.com', 'SecurePass123!');

      expect(result.user, isNotNull);
      expect(result.user?.role, AuthRole.admin);
      expect(container.read(authenticationProvider).user?.email, 'admin@sumeyahotel.com');
      expect(container.read(authenticationProvider).isLoading, isFalse);
    });

    test('AuthenticationProvider handles registration with email confirmation', () async {
      final container = ProviderContainer(overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _MockAuthRepository(
            registerResult: const AuthResult(
              requiresEmailConfirmation: true,
              message: 'Please check your email to confirm your account.',
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(authenticationProvider.notifier);
      final result = await notifier.register(
        name: 'New Guest',
        email: 'guest@example.com',
        phone: '+251900000000',
        nationality: 'Ethiopia',
        password: 'Password123!',
      );

      expect(result.requiresEmailConfirmation, isTrue);
      expect(container.read(authenticationProvider).user, isNull);
      expect(container.read(authenticationProvider).message, contains('confirm'));
    });

    test('AuthenticationProvider handles password reset request', () async {
      final container = ProviderContainer(overrides: [
        authenticationRepositoryProvider.overrideWithValue(
          _MockAuthRepository(
            resetResult: const AuthResult(
              message: 'Password reset instructions were sent to your email.',
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(authenticationProvider.notifier);
      final result = await notifier.resetPassword(email: 'user@example.com');

      expect(result.error, isNull);
      expect(result.message, contains('reset instructions'));
    });

    test('AuthenticationProvider logout clears user state and invalidates session scope', () async {
      final repo = _MockAuthRepository(
        loginResult: const AuthResult(
          user: AuthUser(
            id: 'cashier-1',
            name: 'Cashier User',
            email: 'cashier@sumeyahotel.com',
            phone: '+251922334455',
            nationality: 'Ethiopia',
            role: AuthRole.cashier,
          ),
        ),
      );

      final container = ProviderContainer(overrides: [
        authenticationRepositoryProvider.overrideWithValue(repo),
      ]);
      addTearDown(container.dispose);

      final notifier = container.read(authenticationProvider.notifier);
      await notifier.login('cashier@sumeyahotel.com', 'CashierPass123!');
      expect(container.read(authenticationProvider).user, isNotNull);
      expect(container.read(authenticationProvider).user?.role, AuthRole.cashier);

      await notifier.logout();
      expect(container.read(authenticationProvider).user, isNull);
      expect(repo.wasLoggedOut, isTrue);
    });
  });
}

class _MockAuthRepository extends AuthenticationRepository {
  _MockAuthRepository({
    this.loginResult,
    this.registerResult,
    this.resetResult,
  });

  final AuthResult? loginResult;
  final AuthResult? registerResult;
  final AuthResult? resetResult;
  bool wasLoggedOut = false;

  @override
  Future<AuthResult> login(String email, String password) async {
    return loginResult ?? const AuthResult(error: 'Not configured');
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String nationality,
    required String password,
  }) async {
    return registerResult ?? const AuthResult(error: 'Not configured');
  }

  @override
  Future<AuthResult> resetPassword({required String email}) async {
    return resetResult ?? const AuthResult(error: 'Not configured');
  }

  @override
  Future<AuthResult> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String nationality,
  }) async {
    return const AuthResult(error: 'Not configured');
  }

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> logout() async {
    wasLoggedOut = true;
  }
}
