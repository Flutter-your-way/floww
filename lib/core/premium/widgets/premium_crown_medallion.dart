import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PremiumCrownMedallion extends StatelessWidget {
  const PremiumCrownMedallion({
    super.key,
    this.size = AppSizes.s80,
    this.iconSize = AppIconSizes.xl2,
  });

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppSizes.s2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: context.gradients.primary,
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(
              alpha: AppOpacity.buttonGlowStrong,
            ),
            blurRadius: AppSizes.s36,
            spreadRadius: -AppSizes.s4,
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.backgroundSurface,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.tintStrong,
          ),
          child: Center(child: AppGlyph(AppIcons.premium, size: iconSize)),
        ),
      ),
    );
  }
}
