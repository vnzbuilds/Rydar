import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rydar/data/services/auth_service.dart';
import 'package:rydar/data/services/supabase_bootstrap.dart';

final authServiceProvider = Provider<AuthService>((ref) => const AuthService());

final supabaseReadyProvider = Provider<bool>((ref) => SupabaseBootstrap.isReady);

/// Current Supabase user, or null when logged out / cloud auth disabled.
final authUserProvider = StreamProvider<AuthUserView?>((ref) {
  final service = ref.watch(authServiceProvider);
  if (!service.isAvailable) {
    return Stream.value(null);
  }
  return service.authStateChanges();
});

final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authUserProvider).valueOrNull != null;
});
