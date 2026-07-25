import 'package:flutter_map/flutter_map.dart';

/// Shared basemap tiles for all in-app maps.
///
/// Carto Dark Matter keeps the map on-brand with RYDAR's near-black canvas so
/// the lime route reads as the brightest object on screen.
abstract final class MapTiles {
  static const urlTemplate =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';

  static const subdomains = ['a', 'b', 'c', 'd'];

  static const userAgentPackageName = 'com.rydar.app';

  static const maxNativeZoom = 20;
  static const maxZoom = 20.0;

  /// Attribution required by the OSM/Carto tile terms.
  static const attribution = '© OSM · CARTO';

  /// Shared cached tile provider so every map survives weak mobile data and
  /// re-uses tiles across visits instead of re-downloading them.
  static TileProvider cachingTileProvider() => NetworkTileProvider(
    silenceExceptions: true,
    cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
      maxCacheSize: 300 * 1024 * 1024,
      overrideFreshAge: const Duration(days: 14),
    ),
  );
}
