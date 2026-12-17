import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/services/auth_session_storage.dart';
import 'package:sumeya_hotel_app/data/services/secure_storage_service.dart';

class AuthResult {
  final AuthUser? user;
  final String? error;

  const AuthResult({this.user, this.error});
}

class AuthenticationRepository {
  final AuthSessionStorage _storage;
  final List<AuthUser> _users;
  final Map<String, String> _passwords;

  AuthenticationRepository({required this._storage, List<AuthUser>? users})
    : _users =
          users ??
          [
            const AuthUser(
              id: 'guest-1',
              name: 'Abebe Bikila',
              email: 'guest@sumeyahotel.et',
              phone: '+251 91 234 5678',
              nationality: 'Ethiopia',
              role: AuthRole.guest,
            ),
            const AuthUser(
              id: 'cashier-1',
              name: 'Sara Mohammed',
              email: 'cashier@sumeyahotel.et',
              phone: '+251 92 111 2233',
              nationality: 'Ethiopia',
              role: AuthRole.cashier,
            ),
            const AuthUser(
              id: 'manager-1',
              name: 'Yonas Alemayehu',
              email: 'manager@sumeyahotel.et',
              phone: '+251 93 444 5566',
              nationality: 'Ethiopia',
              role: AuthRole.manager,
            ),
            const AuthUser(
              id: 'admin-1',
              name: 'Selamawit Tadesse',
              email: 'admin@sumeyahotel.et',
              phone: '+251 94 777 8899',
              nationality: 'Ethiopia',
              role: AuthRole.admin,
            ),
          ],
      _passwords = {
        'guest@sumeyahotel.et': 'Sumeya@2026',
        'cashier@sumeyahotel.et': 'Sumeya@2026',
        'manager@sumeyahotel.et': 'Sumeya@2026',
        'admin@sumeyahotel.et': 'Sumeya@2026',
      };

  Future<AuthResult> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _findByEmail(normalizedEmail);
    if (user == null) {
      return const AuthResult(error: 'No account was found for this email.');
    }
    if (_passwords[normalizedEmail] != password) {
      return const AuthResult(error: 'The email or password is incorrect.');
    }
    await _writeSession(user);
    return AuthResult(user: user);
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String nationality,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_findByEmail(normalizedEmail) != null) {
      return const AuthResult(
        error: 'An account already exists for this email.',
      );
    }
    final user = AuthUser(
      id: 'guest-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      nationality: nationality.trim(),
      role: AuthRole.guest,
    );
    _users.add(user);
    _passwords[normalizedEmail] = password;
    await _writeSession(user);
    return AuthResult(user: user);
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = _findByEmail(normalizedEmail);
    if (user == null) {
      return const AuthResult(error: 'No account was found for this email.');
    }
    _passwords[normalizedEmail] = newPassword;
    return AuthResult(user: user);
  }

  Future<AuthResult> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String nationality,
  }) async {
    final index = _users.indexWhere((user) => user.id == userId);
    if (index == -1) {
      return const AuthResult(error: 'The account could not be found.');
    }
    final updated = _users[index].copyWith(
      name: name.trim(),
      phone: phone.trim(),
      nationality: nationality.trim(),
    );
    _users[index] = updated;
    return AuthResult(user: updated);
  }

  Future<AuthUser?> restoreSession() async {
    final session = await _storage.readAuthSession();
    if (session == null) return null;
    final user = _users.where((item) => item.id == session.userId).firstOrNull;
    if (user == null || user.role != session.role) {
      await _storage.clearAuthSession();
      return null;
    }
    return user;
  }

  Future<void> logout() => _storage.clearAuthSession();

  AuthUser? _findByEmail(String email) {
    for (final user in _users) {
      if (user.email.toLowerCase() == email) return user;
    }
    return null;
  }

  Future<void> _writeSession(AuthUser user) {
    return _storage.writeAuthSession(
      AuthSession(
        token: 'mock-token-${user.id}',
        userId: user.id,
        role: user.role,
      ),
    );
  }
}

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepository(storage: ref.watch(secureStorageProvider)),
);
