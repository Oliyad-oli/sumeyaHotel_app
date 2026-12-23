/// Supabase runtime configuration for the Flutter app.
///
/// Provide values via --dart-define (never commit real secrets/keys beyond
/// publishable keys to source). Example:
/// `flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY`
class SupabaseConfig {
  static const String envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static String get url => envUrl;
  static String get anonKey => envAnonKey;

  static bool get isConfigured =>
      envUrl.isNotEmpty &&
      envAnonKey.isNotEmpty &&
      envAnonKey != 'YOUR_COPIED_PUBLISHABLE_KEY';

  static String get missingMessage {
    if (isConfigured) return '';
    return 'Supabase is not configured. Run with --dart-define=SUPABASE_URL=... '
        'and --dart-define=SUPABASE_ANON_KEY=... or populate config/supabase.json';
  }
}
