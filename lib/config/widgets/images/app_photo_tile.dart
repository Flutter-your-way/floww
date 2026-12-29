import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/remote_image.dart';

class AppPhotoTile extends StatelessWidget {
  const AppPhotoTile({
    super.key,
    required this.url,
    required this.fallbackIcon,
    this.bytes,
    this.size = AppSizes.s48,
    this.radius = AppRadius.md,
    this.borderColor,
    this.isLoading = false,
    this.showLoader = false,
  });

  final String? url;
  final IconData fallbackIcon;
  final Uint8List? bytes;
  final double? size;
  final double radius;
  final Color? borderColor;
  final bool isLoading;
  final bool showLoader;

  static const double _decodeHeadroom = 2;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final borderColor = this.borderColor;
    final bytes = this.bytes;
    final extent = size ?? AppSizes.s48;

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: AppShapes.decoration(
        color: context.colors.backgroundElevated,
        borderRadius: borderRadius,
      ),
      foregroundDecoration: borderColor == null
          ? null
          : AppShapes.decoration(
              borderRadius: borderRadius,
              side: BorderSide(color: borderColor, width: AppSizes.s1),
            ),
      child: bytes != null
          ? Image.memory(
              bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              cacheWidth:
                  (extent *
                          _decodeHeadroom *
                          MediaQuery.devicePixelRatioOf(context))
                      .round(),
            )
          : RemoteImage(
              url: url,
              fallbackIcon: fallbackIcon,
              fallbackIconSize: extent / 2,
              isLoading: isLoading,
              showLoader: showLoader,
            ),
    );
  }
}
