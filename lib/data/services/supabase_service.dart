import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sumeya_hotel_app/core/config/supabase_config.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static SupabaseClient get client => Supabase.instance.client;

  static String normalizeUrl(String url) {
    var normalized = url.trim();
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    if (normalized.endsWith('/rest/v1')) {
      normalized = normalized.substring(0, normalized.length - '/rest/v1'.length);
    }
    while (normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized;
  }

  static Future<void> initialize() async {
    if (_initialized || !SupabaseConfig.isConfigured) return;
    final url = normalizeUrl(SupabaseConfig.url);
    await Supabase.initialize(
      url: url,
      anonKey: SupabaseConfig.anonKey.trim(), // ignore: deprecated_member_use
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    _initialized = true;
  }
}

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseService.isInitialized) return null;
  return SupabaseService.client;
});
