import 'package:flutter/foundation.dart';

/// Self-hosted GraphHopper base URL (no trailing slash).
///
/// Set at build time:
/// `--dart-define=RYDAR_ROUTING_BASE_URL=http://192.168.0.105:8989`
///
/// In debug on Android emulator, defaults to host loopback `10.0.2.2:8989`
/// when no dart-define is provided.
class RoutingServerConfig {
  const RoutingServerConfig({this.graphHopperBaseUrl, this.profile = 'motorcycle'});

  final Uri? graphHopperBaseUrl;
  final String profile;

  bool get hasGraphHopper => graphHopperBaseUrl != null;

  static RoutingServerConfig get current {
    const fromEnv = String.fromEnvironment('RYDAR_ROUTING_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return RoutingServerConfig(graphHopperBaseUrl: _normalizeBase(fromEnv));
    }

    if (kDebugMode && !kIsWeb) {
      return RoutingServerConfig(
        graphHopperBaseUrl: Uri.parse('http://10.0.2.2:8989'),
      );
    }

    return const RoutingServerConfig();
  }

  static Uri _normalizeBase(String raw) {
    final uri = Uri.parse(raw);
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw ArgumentError('RYDAR_ROUTING_BASE_URL must be http(s): $raw');
    }
    return uri.replace(path: uri.path.replaceAll(RegExp(r'/$'), ''));
  }
}
