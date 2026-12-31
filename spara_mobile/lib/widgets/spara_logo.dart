import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

class SparaLogo extends StatelessWidget {
  const SparaLogo({
    super.key,
    this.size = 40,
    this.assetPath = markDarkAsset,
    this.fallbackColor = AppColors.primary,
    this.fallbackIconSize,
  });

  static const String markDarkAsset =
      'lib/assets/images/logo_new/logo_only_gelap.svg';
  static const String markLightAsset =
      'lib/assets/images/logo_new/logo_only_terang.svg';
  static const String horizontalDarkAsset =
      'lib/assets/images/logo_new/logo_samping_gelap.svg';
  static const String horizontalLightAsset =
      'lib/assets/images/logo_new/logo_samping_terang.svg';
  static const String verticalDarkAsset =
      'lib/assets/images/logo_new/logo_bawah_gelap.svg';
  static const String verticalLightAsset =
      'lib/assets/images/logo_new/logo_bawah_terang.svg';

  static const double _markAspectRatio = 39 / 42;
  static const double _horizontalAspectRatio = 187 / 49;
  static const double _verticalAspectRatio = 140 / 118;

  final double size;
  final String assetPath;
  final Color fallbackColor;
  final double? fallbackIconSize;

  double get _aspectRatio {
    if (assetPath.contains('logo_samping_')) {
      return _horizontalAspectRatio;
    }
    if (assetPath.contains('logo_bawah_')) {
      return _verticalAspectRatio;
    }
    return _markAspectRatio;
  }

  @override
  Widget build(BuildContext context) {
    final double width = size * _aspectRatio;

    if (!assetPath.toLowerCase().endsWith('.svg')) {
      return Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _fallback(width),
      );
    }

    return SvgPicture.asset(
      assetPath,
      width: width,
      height: size,
      fit: BoxFit.contain,
      semanticsLabel: 'Logo SPARA',
      placeholderBuilder: (_) => SizedBox(width: width, height: size),
      errorBuilder: (_, _, _) => _fallback(width),
    );
  }

  Widget _fallback(double width) {
    return SizedBox(
      width: width,
      height: size,
      child: Center(
        child: Icon(
          Icons.apartment_outlined,
          color: fallbackColor,
          size: fallbackIconSize ?? (size * 0.65),
        ),
      ),
    );
  }
}
