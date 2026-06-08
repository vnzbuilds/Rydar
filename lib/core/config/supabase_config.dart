/// Supabase project credentials (compile-time via `--dart-define`).
///
/// Example:
/// ```bash
/// flutter run \
///   --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///   --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Deep link Supabase should redirect to after email confirmation (mobile app, no web server).
  static const authRedirectScheme = 'com.rydar.rydar';
  static const authRedirectHost = 'login-callback';
  static const authRedirectUrl = '$authRedirectScheme://$authRedirectHost';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
