import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;
import 'package:sumeya_hotel_app/core/config/supabase_config.dart';
import 'package:sumeya_hotel_app/data/models/auth_user.dart';
import 'package:sumeya_hotel_app/data/services/supabase_service.dart';

class AuthResult {
  final AuthUser? user;
  final String? error;
  final String? message;
  final bool requiresEmailConfirmation;

  const AuthResult({
    this.user,
    this.error,
    this.message,
    this.requiresEmailConfirmation = false,
  });
}

class AuthenticationRepository {
  SupabaseClient get _client => SupabaseService.client;

  bool get isConfigured => SupabaseConfig.isConfigured && SupabaseService.isInitialized;

  Future<AuthResult> login(String email, String password) async {
    if (!isConfigured) return AuthResult(error: SupabaseConfig.missingMessage);
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) {
        return const AuthResult(error: 'Sign-in failed. Please try again.');
      }
      final profile = await _fetchProfile(user.id, fallbackEmail: user.email ?? email.trim());
      return AuthResult(user: profile);
    } on AuthException catch (e) {
      return AuthResult(error: _friendlyAuthError(e));
    } catch (e) {
      debugPrint('Login error: $e');
      return const AuthResult(error: 'Unable to sign in right now. Please try again.');
    }
  }

  Future<AuthResult> register({
    required String name,
    required String email,
    required String phone,
    required String nationality,
    required String password,
  }) async {
    if (!isConfigured) return AuthResult(error: SupabaseConfig.missingMessage);
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {
          'full_name': name.trim(),
          'phone': phone.trim(),
          'nationality': nationality.trim(),
        },
      );
      final user = response.user;
      if (user == null) {
        return const AuthResult(error: 'Registration failed. Please try again.');
      }
      // If email confirmation is enabled, there may be no active session yet.
      if (response.session == null) {
        return const AuthResult(
          requiresEmailConfirmation: true,
          message:
              'Account created. Please check your email to confirm your account before signing in.',
        );
      }
      // Profile row is created automatically by the auth.users database trigger
      // with role='guest'. Direct client inserts are disabled in Phase 4.
      final profile = await _fetchProfile(user.id, fallbackEmail: user.email ?? email.trim());
      return AuthResult(user: profile);
    } on AuthException catch (e) {
      return AuthResult(error: _friendlyAuthError(e));
    } catch (e) {
      debugPrint('Register error: $e');
      return const AuthResult(error: 'Unable to create account right now. Please try again.');
    }
  }

  Future<AuthResult> resetPassword({required String email}) async {
    if (!isConfigured) return AuthResult(error: SupabaseConfig.missingMessage);
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
      return const AuthResult(
        message: 'Password reset instructions were sent to your email address.',
      );
    } on AuthException catch (e) {
      return AuthResult(error: _friendlyAuthError(e));
    } catch (e) {
      debugPrint('Reset password error: $e');
      return const AuthResult(error: 'Unable to send reset instructions right now.');
    }
  }

  Future<AuthResult> updateProfile({
    required String userId,
    required String name,
    required String phone,
    required String nationality,
  }) async {
    if (!isConfigured) return AuthResult(error: SupabaseConfig.missingMessage);
    try {
      await _client.from('profiles').update({
        'full_name': name.trim(),
        'phone': phone.trim(),
        'nationality': nationality.trim(),
      }).eq('id', userId);
      final profile = await _fetchProfile(userId);
      return AuthResult(user: profile);
    } on PostgrestException catch (e) {
      debugPrint('Update profile error: ${e.message}');
      return const AuthResult(error: 'Unable to update profile right now.');
    } catch (e) {
      debugPrint('Update profile error: $e');
      return const AuthResult(error: 'Unable to update profile right now.');
    }
  }

  Future<AuthResult> changePassword({required String newPassword}) async {
    if (!isConfigured) return AuthResult(error: SupabaseConfig.missingMessage);
    try {
      final user = _client.auth.currentUser;
      if (user == null) {
        return const AuthResult(error: 'Please sign in again to change your password.');
      }
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return const AuthResult(message: 'Password updated successfully.');
    } on AuthException catch (e) {
      return AuthResult(error: _friendlyAuthError(e));
    } catch (e) {
      debugPrint('Change password error: $e');
      return const AuthResult(error: 'Unable to update password right now.');
    }
  }

  Future<AuthUser?> restoreSession() async {
    if (!isConfigured) return null;
    try {
      final session = _client.auth.currentSession;
      final user = _client.auth.currentUser;
      if (session == null || user == null) return null;
      return await _fetchProfile(user.id, fallbackEmail: user.email);
    } catch (e) {
      debugPrint('Restore session error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    if (!isConfigured) return;
    try {
      await _client.auth.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
      rethrow;
    }
  }

  Future<AuthUser> _fetchProfile(String userId, {String? fallbackEmail}) async {
    final data = await _client
        .from('profiles')
        .select('id, full_name, email, phone, nationality, role, account_status')
        .eq('id', userId)
        .maybeSingle();

    if (data == null) {
      // Fallback if trigger/profile is delayed/missing. Keep role as guest.
      final user = _client.auth.currentUser;
      return AuthUser(
        id: userId,
        name: (user?.userMetadata?['full_name'] as String?)?.trim().isNotEmpty == true
            ? (user!.userMetadata!['full_name'] as String).trim()
            : (fallbackEmail ?? user?.email ?? 'Sumeya Guest'),
        email: fallbackEmail ?? user?.email ?? '',
        phone: (user?.userMetadata?['phone'] as String?) ?? '',
        nationality: (user?.userMetadata?['nationality'] as String?) ?? '',
        role: AuthRole.guest,
      );
    }

    final status = (data['account_status'] as String?) ?? 'active';
    if (status != 'active') {
      await _client.auth.signOut();
      throw const AuthException('This account is not active. Please contact support.');
    }

    return AuthUser(
      id: data['id'] as String,
      name: (data['full_name'] as String?)?.trim().isNotEmpty == true
          ? (data['full_name'] as String).trim()
          : (fallbackEmail ?? (data['email'] as String? ?? 'Sumeya User')),
      email: (data['email'] as String?) ?? fallbackEmail ?? '',
      phone: (data['phone'] as String?) ?? '',
      nationality: (data['nationality'] as String?) ?? '',
      role: AuthRoleX.fromString((data['role'] as String?) ?? 'guest'),
    );
  }

  String _friendlyAuthError(AuthException e) {
    final message = e.message.trim();
    if (message.isEmpty) {
      return 'Authentication failed. Please try again.';
    }

    // Prefer Supabase's safe, user-facing auth message (credentials, duplicate
    // account, password policy, etc.) instead of a generic fallback.
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Invalid login credentials.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Please confirm your email address before signing in.';
    }
    if (lower.contains('user already registered')) {
      return 'User already registered.';
    }

    return message;
  }
}

final authenticationRepositoryProvider = Provider<AuthenticationRepository>(
  (ref) => AuthenticationRepository(),
);
