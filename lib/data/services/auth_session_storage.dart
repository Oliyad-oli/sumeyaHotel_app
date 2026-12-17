import 'package:sumeya_hotel_app/data/models/auth_user.dart';

abstract class AuthSessionStorage {
  Future<void> writeAuthSession(AuthSession session);

  Future<AuthSession?> readAuthSession();

  Future<void> clearAuthSession();
}
