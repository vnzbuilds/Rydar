import 'package:rydar/core/config/supabase_config.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUserView {
  const AuthUserView({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;
}

/// Email/password auth backed by Supabase Auth.
class AuthService {
  const AuthService();

  bool get isAvailable => SupabaseBootstrap.isReady;

  SupabaseClient get _client {
    final client = SupabaseBootstrap.client;
    if (client == null) {
      throw StateError('Supabase is not configured');
    }
    return client;
  }

  AuthUserView? get currentUser {
    if (!isAvailable) return null;
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return _mapUser(user);
  }

  Stream<AuthUserView?> authStateChanges() {
    if (!isAvailable) return Stream.value(null);
    return _client.auth.onAuthStateChange.map((event) {
      final user = event.session?.user;
      return user == null ? null : _mapUser(user);
    });
  }

  /// Returns the signed-in user, or null when email confirmation is required.
  Future<AuthUserView?> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      emailRedirectTo: SupabaseConfig.authRedirectUrl,
      data: displayName == null ? null : {'display_name': displayName.trim()},
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Sign up failed — try again.');
    }
    if (response.session == null) {
      return null;
    }
    return _mapUser(user);
  }

  Future<AuthUserView> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Sign in failed.');
    }
    return _mapUser(user);
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> resendSignupConfirmation(String email) async {
    await _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: SupabaseConfig.authRedirectUrl,
    );
  }

  AuthUserView _mapUser(User user) {
    final meta = user.userMetadata ?? {};
    final name = (meta['display_name'] as String?)?.trim();
    final email = user.email ?? '';
    return AuthUserView(
      id: user.id,
      email: email,
      displayName: (name != null && name.isNotEmpty)
          ? name
          : (email.isNotEmpty ? email.split('@').first : 'Rydar user'),
    );
  }
}
