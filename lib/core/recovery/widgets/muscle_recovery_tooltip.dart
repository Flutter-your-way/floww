import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/effects/inner_glow.dart';
import 'package:floww/config/widgets/effects/liquid_glass.dart';
import 'package:floww/core/recovery/models/muscle_recovery_item.dart';
import 'package:floww/core/recovery/widgets/muscle_status_palette.dart';

class MuscleRecoveryTooltip extends StatelessWidget {
  const MuscleRecoveryTooltip({super.key, required this.item});

  final MuscleRecoveryItem item;

  static const double _radius = AppRadius.xl;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = item.status.highlightColor(colors);
    final shape = BorderRadius.circular(_radius);

    return LiquidGlass(
      borderRadius: shape,
      blurSigma: AppGlass.blurSigmaLight,
      refraction: AppGlass.refraction,
      thickness: AppGlass.edgeThicknessTight,
      fillOpacity: AppGlass.fillOpacity,
      shadows: [
        BoxShadow(
          color: accent.withValues(alpha: AppOpacity.buttonGlowStrong),
          blurRadius: AppSizes.s32,
          offset: const Offset(0, AppSizes.s8),
          spreadRadius: -AppSizes.s8,
        ),
        BoxShadow(
          color: colors.backgroundPrimary.withValues(
            alpha: AppGlass.shadowOpacity,
          ),
          blurRadius: AppGlass.shadowBlur,
          offset: const Offset(0, AppGlass.shadowOffset),
        ),
      ],
      child: DecoratedBox(
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary.withValues(
            alpha: AppOpacity.frostedCard,
          ),
          borderRadius: shape,
          side: BorderSide(
            color: accent.withValues(alpha: AppOpacity.accentCardBorder),
            width: AppSizes.s1,
          ),
        ),
        child: ClipRSuperellipse(
          borderRadius: shape,
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.lg,
                ),
                child: _TooltipContent(item: item, accent: accent),
              ),
              Positioned.fill(
                child: InnerGlow(
                  color: accent.withValues(alpha: AppOpacity.innerGlow),
                  radius: _radius,
                  blur: AppSizes.s16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TooltipContent extends StatelessWidget {
  const _TooltipContent({required this.item, required this.accent});

  final MuscleRecoveryItem item;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.group.label.toUpperCase(),
          style: AppTypography.bodyLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          '${item.percent}%',
          style: AppTypography.bodyHeadlineBoldTight.copyWith(
            color: accent,
            shadows: [
              Shadow(
                color: accent.withValues(alpha: AppOpacity.guideGlow),
                blurRadius: AppSizes.s16,
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        _StatusPill(label: item.status.label.toUpperCase(), accent: accent),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: AppShapes.decoration(
        color: accent.withValues(alpha: AppOpacity.accentCardFill),
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(
          color: accent.withValues(alpha: AppOpacity.accentCardBorderQuiet),
          width: AppSizes.s1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: AppOpacity.guideGlow),
                    blurRadius: AppSizes.s6,
                  ),
                ],
              ),
              child: const SizedBox.square(dimension: AppSizes.s6),
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.bodySmallMedium.copyWith(color: accent),
            ),
          ],
        ),
      ),
    );
  }
}
