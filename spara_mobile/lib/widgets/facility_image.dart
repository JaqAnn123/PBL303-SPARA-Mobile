import 'package:flutter/material.dart';

import '../models/facility_model.dart';
import '../services/api_client.dart';
import '../theme/app_icons.dart';

class FacilityImage extends StatelessWidget {
  const FacilityImage({
    super.key,
    required this.facility,
    this.width,
    this.height,
    this.iconSize = 52,
    this.fit = BoxFit.cover,
    this.placeholderBackgroundColor,
    this.placeholderIconColor,
  });

  final Facility facility;
  final double? width;
  final double? height;
  final double iconSize;
  final BoxFit fit;
  final Color? placeholderBackgroundColor;
  final Color? placeholderIconColor;

  Widget _placeholder() {
    final icon = Icon(
      AppIcons.forFacilityType(facility.type),
      size: iconSize,
      color: placeholderIconColor ?? Colors.white38,
    );

    if (placeholderBackgroundColor != null) {
      return Container(
        width: width,
        height: height,
        color: placeholderBackgroundColor,
        child: Center(child: icon),
      );
    }

    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1B4F4A), Color(0xFF2C7A72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(child: icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = ApiClient.instance.mediaUrl(facility.imageUrl) ?? '';
    if (url.isEmpty) return _placeholder();
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _placeholder(),
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }
}
