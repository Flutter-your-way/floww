import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class StatusMarkBadge extends StatelessWidget {
  const StatusMarkBadge({
    super.key,
    this.icon = AppIcons.check,
    this.size = AppSizes.s24,
    this.iconSize,
  });

  final IconData icon;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = icon == AppIcons.close ? colors.destructive : colors.success;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: AppOpacity.softGlow),
        border: Border.all(
          color: accent.withValues(alpha: AppOpacity.barGlow),
          width: AppSizes.s1,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: AppOpacity.buttonGlow),
            blurRadius: AppSizes.s12,
            spreadRadius: -AppSizes.s2,
          ),
        ],
      ),
      child: AppGlyph(
        icon,
        size: iconSize ?? size * AppIconSizes.badgeRatio,
        glow: false,
      ),
    );
  }
}
