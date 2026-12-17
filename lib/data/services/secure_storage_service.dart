import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/services/auth_session_storage.dart';

/// Secure key-value persistence wrapper prepared for authentication tokens
/// and user preferences.
class SecureStorageService implements AuthSessionStorage {
  final FlutterSecureStorage _storage;

  const SecureStorageService([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String keyAuthToken = 'sumeya_auth_token';
  static const String keyAuthUserId = 'sumeya_auth_user_id';
  static const String keyAuthRole = 'sumeya_auth_role';
  static const String keyOnboardingCompleted = 'sumeya_onboarding_completed';

  Future<void> write({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  Future<String?> read(String key) {
    return _storage.read(key: key);
  }

  Future<void> delete(String key) {
    return _storage.delete(key: key);
  }

  Future<void> setOnboardingCompleted(bool completed) {
    return write(
      key: keyOnboardingCompleted,
      value: completed ? 'true' : 'false',
    );
  }

  @override
  Future<void> writeAuthSession(AuthSession session) async {
    await Future.wait([
      write(key: keyAuthToken, value: session.token),
      write(key: keyAuthUserId, value: session.userId),
      write(key: keyAuthRole, value: session.role.name),
    ]);
  }

  @override
  Future<AuthSession?> readAuthSession() async {
    final values = await Future.wait([
      read(keyAuthToken),
      read(keyAuthUserId),
      read(keyAuthRole),
    ]);
    final token = values[0];
    final userId = values[1];
    final role = values[2];
    if (token == null || userId == null || role == null) return null;
    return AuthSession(
      token: token,
      userId: userId,
      role: AuthRoleX.fromString(role),
    );
  }

  @override
  Future<void> clearAuthSession() async {
    await Future.wait([
      delete(keyAuthToken),
      delete(keyAuthUserId),
      delete(keyAuthRole),
    ]);
  }
}

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return const SecureStorageService();
});
