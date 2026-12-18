import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class PremiumBestValueTag extends StatelessWidget {
  const PremiumBestValueTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = colors.backgroundPrimary;
    final radius = BorderRadius.circular(AppRadius.full);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: radius,
      ),
      child: Container(
        height: AppSizes.s24,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: AppShapes.decoration(
          gradient: context.gradients.badgeSoftGold,
          borderRadius: radius,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGlyph(
              AppIcons.premium,
              size: AppIconSizes.xs,
              color: ink,
              glow: false,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label.toUpperCase(),
              maxLines: 1,
              style: AppTypography.bodySmallExtraBold.copyWith(
                color: ink,
                letterSpacing: AppSizes.s1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
