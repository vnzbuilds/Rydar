/// Bundled Figma / Figma Make assets (SVG from design file).
abstract final class FigmaAssets {
  static const String motoIllustration = 'assets/figma/moto_illustration.svg';
  static const String carIllustration = 'assets/figma/car_illustration.svg';
  static const String seatDiagram6 = 'assets/figma/seat_diagram_6.svg';
  static const String seatDiagram4 = 'assets/figma/seat_diagram_4.svg';

  /// Remote fallbacks (Figma MCP, ~7 day TTL).
  static const String motoIllustrationNetwork =
      'https://www.figma.com/api/mcp/asset/1b396a9c-65ba-4fbb-94a8-d0fe91054ebb';
  static const String carIllustrationNetwork =
      'https://www.figma.com/api/mcp/asset/b8efe394-4a36-4c8d-b2c3-b2a1d2c1a293';
  static const String carSeatDiagram6Network =
      'https://www.figma.com/api/mcp/asset/9f72a058-cb8c-496f-a270-83367b2a4833';
  static const String carSeatDiagram4Network =
      'https://www.figma.com/api/mcp/asset/f5702f8d-63ba-4dd8-b548-c51382fda39b';
}
