import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/premium/models/paywall_view_data.dart';

class PaywallPlanCard extends StatelessWidget {
  const PaywallPlanCard({
    super.key,
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final PaywallPlanOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = option.badge;

    return PressScale(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: AppMotion.paywallSelect,
            curve: AppMotion.enter,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            decoration: AppShapes.decoration(
              color: isSelected ? colors.bgTinted : colors.backgroundSecondary,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              side: BorderSide(
                color: isSelected ? colors.primary : colors.borderSubtle,
                width: isSelected ? AppSizes.s2 : AppSizes.s1,
              ),
              shadows: [
                BoxShadow(
                  color: colors.primary.withValues(
                    alpha: isSelected ? AppOpacity.buttonGlow : 0,
                  ),
                  blurRadius: AppSizes.s24,
                  spreadRadius: -AppSizes.s4,
                ),
              ],
            ),
            child: Row(
              children: [
                _PlanRadio(isSelected: isSelected),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        option.title,
                        style: AppTypography.bodyLargeSemiBold.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        option.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: isSelected
                              ? colors.textSecondary
                              : colors.textSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Text(
                  option.priceLabel,
                  style: AppTypography.bodyLargeBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: -AppSpacing.lg,
              right: AppSpacing.xl,
              child: AppStatusChip(
                label: badge,
                height: AppSizes.s24,
                labelStyle: AppTypography.labelSmallSemiBold,
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanRadio extends StatelessWidget {
  const _PlanRadio({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: AppMotion.paywallSelect,
      curve: AppMotion.enter,
      width: AppSizes.s24,
      height: AppSizes.s24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected ? colors.primary : Colors.transparent,
        border: Border.all(
          color: isSelected ? colors.primary : colors.borderMedium,
          width: AppSizes.s2,
        ),
      ),
      child: AnimatedOpacity(
        duration: AppMotion.paywallSelect,
        opacity: isSelected ? 1 : 0,
        child: AppGlyph(
          AppIcons.check,
          size: AppIconSizes.xs,
          color: colors.backgroundPrimary,
          monochrome: true,
          glow: false,
        ),
      ),
    );
  }
}
