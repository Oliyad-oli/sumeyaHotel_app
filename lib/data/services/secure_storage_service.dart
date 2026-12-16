import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure key-value persistence wrapper prepared for authentication tokens
/// and user preferences.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  const SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String keyAuthToken = 'sumeya_auth_token';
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
}

final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return const SecureStorageService();
});
