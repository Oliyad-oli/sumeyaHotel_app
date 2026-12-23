import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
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
    if (_initialized) return;

    String resolvedUrl = SupabaseConfig.url;
    String resolvedKey = SupabaseConfig.anonKey;

    if (resolvedUrl.isEmpty || resolvedKey.isEmpty || resolvedKey == 'YOUR_COPIED_PUBLISHABLE_KEY') {
      try {
        final configFile = File('config/supabase.json');
        if (await configFile.exists()) {
          final content = await configFile.readAsString();
          final data = jsonDecode(content) as Map<String, dynamic>;
          final fileUrl = data['SUPABASE_URL'] as String?;
          final fileKey = data['SUPABASE_ANON_KEY'] as String?;
          if (fileUrl != null && fileUrl.trim().isNotEmpty && fileUrl != 'https://supabase.co') {
            resolvedUrl = fileUrl.trim();
          }
          if (fileKey != null && fileKey.trim().isNotEmpty && fileKey != 'YOUR_COPIED_PUBLISHABLE_KEY') {
            resolvedKey = fileKey.trim();
          }
        }
      } catch (e) {
        debugPrint('Failed to load config/supabase.json: $e');
      }
    }

    if (resolvedUrl.isEmpty || resolvedKey.isEmpty || resolvedKey == 'YOUR_COPIED_PUBLISHABLE_KEY') {
      return;
    }

    final url = normalizeUrl(resolvedUrl);
    await Supabase.initialize(
      url: url,
      anonKey: resolvedKey.trim(), // ignore: deprecated_member_use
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
