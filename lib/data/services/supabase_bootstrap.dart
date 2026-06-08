import 'package:flutter/foundation.dart';
import 'package:rydar/core/config/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class SupabaseBootstrap {
  static bool _initialized = false;

  static bool get isReady => _initialized && SupabaseConfig.isConfigured;

  static SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  /// Returns false when URL/key are missing — app keeps working offline.
  static Future<bool> initialize() async {
    if (_initialized) return SupabaseConfig.isConfigured;
    if (!SupabaseConfig.isConfigured) {
      debugPrint(
        'Supabase: SUPABASE_URL / SUPABASE_ANON_KEY not set — cloud auth disabled.',
      );
      return false;
    }

    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        detectSessionInUri: true,
      ),
    );
    _initialized = true;
    debugPrint('Supabase: initialized');
    return true;
  }
}
