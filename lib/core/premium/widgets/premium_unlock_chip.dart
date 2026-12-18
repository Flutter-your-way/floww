import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/premium/models/premium_view_data.dart';

class PremiumUnlockChip extends StatelessWidget {
  const PremiumUnlockChip({
    super.key,
    required this.feature,
    required this.progress,
  });

  static const Interval _appear = Interval(0, 0.4, curve: Curves.easeOutCubic);
  static const double _popSpan = 0.35;

  final PremiumFeature feature;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appear = _appear.transform(progress.clamp(0.0, 1.0));
    final unlocked = progress >= AppMotion.premiumUnlockPoint;
    final popLocal = ((progress - AppMotion.premiumUnlockPoint) / _popSpan)
        .clamp(0.0, 1.0);
    final pop = unlocked
        ? 1 + (AppMotion.premiumIconPopScale - 1) * math.sin(math.pi * popLocal)
        : 1.0;
    final scale =
        AppMotion.premiumChipStartScale +
        (1 - AppMotion.premiumChipStartScale) * appear;

    return Opacity(
      opacity: appear,
      child: Transform.scale(
        scale: scale,
        child: Container(
          height: AppSizes.s36,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: AppShapes.decoration(
            color: unlocked ? colors.bgTinted : colors.backgroundSurface,
            borderRadius: BorderRadius.circular(AppRadius.full),
            side: BorderSide(
              color: unlocked ? colors.borderGlow : colors.borderSubtle,
              width: AppSizes.s1,
            ),
            shadows: [
              BoxShadow(
                color: colors.primary.withValues(
                  alpha: unlocked ? AppOpacity.softGlow : 0,
                ),
                blurRadius: AppSizes.s12,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.scale(
                scale: pop,
                child: unlocked
                    ? AppGlyph(feature.icon, size: AppIconSizes.xs)
                    : AppGlyph(
                        AppIcons.lock,
                        size: AppIconSizes.xs,
                        color: colors.textSubtle,
                        monochrome: true,
                        glow: false,
                      ),
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                feature.title,
                maxLines: 1,
                style: AppTypography.bodySmallSemiBold.copyWith(
                  color: unlocked ? colors.textPrimary : colors.textSubtle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
