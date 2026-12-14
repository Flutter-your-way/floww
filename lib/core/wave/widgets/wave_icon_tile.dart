import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WaveIconTile extends StatelessWidget {
  const WaveIconTile({
    super.key,
    required this.icon,
    this.iconColor,
    this.size = AppSizes.s44,
    this.radius = AppRadius.md,
    this.backgroundColor,
    this.borderColor,
  });

  final IconData icon;
  final Color? iconColor;
  final double size;
  final double radius;
  final Color? backgroundColor;
  final Color? borderColor;

  static const double _iconScale = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      alignment: Alignment.center,
      decoration: AppShapes.decoration(
        color: backgroundColor ?? context.colors.backgroundSurface,
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: borderColor ?? context.colors.borderSubtle,
          width: AppSizes.s1,
        ),
      ),
      child: AppGlyph(
        icon,
        size: size * _iconScale,
        color: iconColor ?? context.colors.primary,
      ),
    );
  }
}
