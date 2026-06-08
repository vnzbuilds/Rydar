/// Shared basemap tiles for all in-app maps.
///
/// Carto Voyager (light) keeps roads, labels, and POIs readable on phone screens.
abstract final class MapTiles {
  static const urlTemplate =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';

  static const subdomains = ['a', 'b', 'c', 'd'];

  static const userAgentPackageName = 'com.rydar.app';

  static const maxNativeZoom = 20;
  static const maxZoom = 20.0;
}
