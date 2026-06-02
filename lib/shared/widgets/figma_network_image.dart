import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rydar/core/constants/figma_assets.dart';
import 'package:rydar/shared/widgets/vehicle_illustrations.dart';

/// Bundled Figma SVG with optional network fallback.
class FigmaAssetImage extends StatelessWidget {
  const FigmaAssetImage({
    super.key,
    required this.assetPath,
    this.networkUrl,
    this.width,
    this.height,
    this.opacity = 1,
    this.fallbackIcon,
  });

  final String assetPath;
  final String? networkUrl;
  final double? width;
  final double? height;
  final double opacity;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final resolvedWidth = width;
    final resolvedHeight = height;

    return Opacity(
      opacity: opacity,
      child: _buildAsset(
        path: assetPath,
        width: resolvedWidth,
        height: resolvedHeight,
        onError: () => _buildNetworkFallback(
          width: resolvedWidth,
          height: resolvedHeight,
        ),
      ),
    );
  }

  Widget _buildAsset({
    required String path,
    required double? width,
    required double? height,
    required Widget Function() onError,
  }) {
    if (_isSvg(path)) {
      return SvgPicture.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => onError(),
      );
    }

    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => onError(),
    );
  }

  Widget _buildNetworkFallback({
    required double? width,
    required double? height,
  }) {
    if (networkUrl == null) {
      return _buildIconFallback(width: width, height: height);
    }

    if (_isSvg(networkUrl!)) {
      return SvgPicture.network(
        networkUrl!,
        width: width,
        height: height,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => SizedBox(width: width, height: height),
      );
    }

    return Image.network(
      networkUrl!,
      width: width,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _buildIconFallback(width: width, height: height),
    );
  }

  Widget _buildIconFallback({
    required double? width,
    required double? height,
  }) {
    if (assetPath == FigmaAssets.motoIllustration) {
      return MotoIllustration(width: width ?? 110, height: height ?? 72);
    }
    if (assetPath == FigmaAssets.carIllustration) {
      return CarIllustration(width: width ?? 110, height: height ?? 68);
    }
    if (fallbackIcon != null) {
      return Icon(
        fallbackIcon,
        size: (height ?? 48) * 0.7,
        color: Colors.white38,
      );
    }

    return SizedBox(width: width, height: height);
  }

  bool _isSvg(String path) => path.toLowerCase().endsWith('.svg');
}
