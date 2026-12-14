import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutPhotoBadge extends StatelessWidget {
  const WorkoutPhotoBadge({
    super.key,
    required this.label,
    this.icon,
    this.showsWave = false,
  });

  final String label;
  final IconData? icon;
  final bool showsWave;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;

    return Container(
      height: AppSizes.s28,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: AppShapes.decoration(
        color: colors.scrim,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showsWave)
            const WaveAvatarBadge(size: AppSizes.s18, contained: true)
          else if (icon != null)
            Container(
              width: AppSizes.s18,
              height: AppSizes.s18,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
              child: AppGlyph(
                icon,
                size: AppIconSizes.xs,
                color: colors.backgroundPrimary,
              ),
            )
          else
            Container(
              width: AppSizes.s6,
              height: AppSizes.s6,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          SizedBox(width: AppSpacing.sm),
          Text(
            label,
            maxLines: 1,
            style: AppTypography.bodySmallSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
