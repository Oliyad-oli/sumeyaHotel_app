import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/repositories/authentication_repository.dart';
import 'package:sumeya_hotel_app/data/services/auth_session_storage.dart';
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

  test('demo login writes a restorable authenticated session', () async {
    final storage = _FakeAuthSessionStorage();
    final repository = AuthenticationRepository(storage: storage);

    final login = await repository.login('guest@sumeyahotel.et', 'Sumeya@2026');

    expect(login.user?.role, AuthRole.guest);
    expect(storage.session?.userId, 'guest-1');
    expect(await repository.restoreSession(), isNotNull);
  });

  test(
    'register creates a guest account and logout clears the session',
    () async {
      final storage = _FakeAuthSessionStorage();
      final repository = AuthenticationRepository(storage: storage);

      final registered = await repository.register(
        name: 'Test Guest',
        email: 'test@example.com',
        phone: '+251 91 000 0000',
        nationality: 'Ethiopia',
        password: 'TestPass123',
      );

      expect(registered.user?.role, AuthRole.guest);
      expect(registered.user?.email, 'test@example.com');
      expect(storage.session, isNotNull);

      await repository.logout();
      expect(storage.session, isNull);
    },
  );

  test('reset password updates the mock credential', () async {
    final storage = _FakeAuthSessionStorage();
    final repository = AuthenticationRepository(storage: storage);

    final reset = await repository.resetPassword(
      email: 'guest@sumeyahotel.et',
      newPassword: 'NewPass123',
    );
    final login = await repository.login('guest@sumeyahotel.et', 'NewPass123');

    expect(reset.user, isNotNull);
    expect(login.user?.email, 'guest@sumeyahotel.et');
  });

  test('profile update modifies the authenticated guest data', () async {
    final storage = _FakeAuthSessionStorage();
    final repository = AuthenticationRepository(storage: storage);

    final login = await repository.login('guest@sumeyahotel.et', 'Sumeya@2026');
    final updated = await repository.updateProfile(
      userId: login.user!.id,
      name: 'Updated Guest',
      phone: '+251 91 999 8888',
      nationality: 'Kenya',
    );

    expect(updated.user?.name, 'Updated Guest');
    expect(updated.user?.phone, '+251 91 999 8888');
    expect(updated.user?.nationality, 'Kenya');
  });
}

class _FakeAuthSessionStorage implements AuthSessionStorage {
  AuthSession? session;

  @override
  Future<void> clearAuthSession() async {
    session = null;
  }

  @override
  Future<AuthSession?> readAuthSession() async => session;

  @override
  Future<void> writeAuthSession(AuthSession session) async {
    this.session = session;
  }
}
