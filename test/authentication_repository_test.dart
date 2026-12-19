import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/core/config/supabase_config.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';
import 'package:sumeya_hotel_app/features/authentication/presentation/providers/authentication_provider.dart';

void main() {
  test('authentication provider starts in a resolved state', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final state = container.read(authenticationProvider);

    expect(state.isInitialized, isTrue);
    expect(state.isLoading, isFalse);
    expect(state.user, isNull);
  });

  test('supabase config is empty by default in tests', () {
    expect(SupabaseConfig.isConfigured, isFalse);
    expect(SupabaseConfig.missingMessage, contains('--dart-define=SUPABASE_URL'));
  });

  test('login stores authenticated user on success', () async {
    final container = ProviderContainer(overrides: [
      authenticationRepositoryProvider.overrideWithValue(_FakeAuthRepository(
        loginResult: const AuthResult(
          user: AuthUser(
            id: 'guest-1',
            name: 'Test Guest',
            email: 'guest@example.com',
            phone: '+251900000000',
            nationality: 'Ethiopia',
            role: AuthRole.guest,
          ),
        ),
      )),
    ]);
    addTearDown(container.dispose);

    final result = await container.read(authenticationProvider.notifier).login('guest@example.com', 'Password123');

    expect(result.user?.role, AuthRole.guest);
    expect(container.read(authenticationProvider).user?.email, 'guest@example.com');
  });

  test('register returns confirmation message when email verification is required', () async {
    final container = ProviderContainer(overrides: [
      authenticationRepositoryProvider.overrideWithValue(_FakeAuthRepository(
        registerResult: const AuthResult(
          requiresEmailConfirmation: true,
          message: 'Check your email to confirm your account.',
        ),
      )),
    ]);
    addTearDown(container.dispose);

    final result = await container.read(authenticationProvider.notifier).register(
      name: 'Test Guest',
      email: 'test@example.com',
      phone: '+251910000000',
      nationality: 'Ethiopia',
      password: 'TestPass123',
    );

    expect(result.requiresEmailConfirmation, isTrue);
    expect(container.read(authenticationProvider).user, isNull);
    expect(container.read(authenticationProvider).message, contains('confirm'));
  });

  test('reset password returns message and no user session', () async {
    final container = ProviderContainer(overrides: [
      authenticationRepositoryProvider.overrideWithValue(_FakeAuthRepository(
        resetResult: const AuthResult(message: 'Password reset instructions were sent.'),
      )),
    ]);
    addTearDown(container.dispose);

    final result = await container.read(authenticationProvider.notifier).resetPassword(email: 'guest@example.com');

    expect(result.error, isNull);
    expect(result.message, contains('reset'));
    expect(container.read(authenticationProvider).user, isNull);
  });

  test('logout clears authenticated state', () async {
    final repo = _FakeAuthRepository(
      loginResult: const AuthResult(
        user: AuthUser(
          id: 'guest-1',
          name: 'Test Guest',
          email: 'guest@example.com',
          phone: '',
          nationality: '',
          role: AuthRole.guest,
        ),
      ),
    );
    final container = ProviderContainer(overrides: [
      authenticationRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);

    await container.read(authenticationProvider.notifier).login('guest@example.com', 'Password123');
    expect(container.read(authenticationProvider).user, isNotNull);

    await container.read(authenticationProvider.notifier).logout();
    expect(container.read(authenticationProvider).user, isNull);
    expect(repo.loggedOut, isTrue);
  });
}

class _FakeAuthRepository extends AuthenticationRepository {
  _FakeAuthRepository({this.loginResult, this.registerResult, this.resetResult});

  final AuthResult? loginResult;
  final AuthResult? registerResult;
  final AuthResult? resetResult;
  bool loggedOut = false;

  @override
  Future<AuthResult> login(String email, String password) async => loginResult ?? const AuthResult(error: 'not configured');

  @override
  Future<AuthResult> register({required String name, required String email, required String phone, required String nationality, required String password}) async => registerResult ?? const AuthResult(error: 'not configured');

  @override
  Future<AuthResult> resetPassword({required String email}) async => resetResult ?? const AuthResult(error: 'not configured');

  @override
  Future<AuthResult> updateProfile({required String userId, required String name, required String phone, required String nationality}) async => const AuthResult(error: 'not configured');

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> logout() async {
    loggedOut = true;
  }
}
