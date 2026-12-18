import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';

class ProfileChoiceRow extends StatelessWidget {
  const ProfileChoiceRow({
    super.key,
    required this.choice,
    required this.isSelected,
    required this.onTap,
  });

  final ProfileChoice choice;
  final bool isSelected;
  final VoidCallback onTap;

  void _handleTap() {
    HapticManager.selection();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = choice.icon;
    final description = choice.description;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppMotion.press,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.bgTinted : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: isSelected ? colors.primary : colors.borderSubtle,
            width: AppSizes.s1,
          ),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              AppIconTile(
                icon: icon,
                size: AppSizes.s40,
                iconSize: AppIconSizes.sm,
                radius: AppRadius.md,
                backgroundColor: colors.backgroundElevated,
              ),
              const SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: AppMotion.press,
                    curve: Curves.easeOut,
                    style: AppTypography.labelMediumSemiBold.copyWith(
                      color: isSelected ? colors.primary : colors.textPrimary,
                    ),
                    child: Text(choice.label),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmallRegularTight.copyWith(
                        color: colors.textSubtle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            ProfileChoiceCheck(isSelected: isSelected),
          ],
        ),
      ),
    );
  }
}

class ProfileChoiceCheck extends StatelessWidget {
  const ProfileChoiceCheck({super.key, required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      duration: AppMotion.press,
      curve: Curves.easeOut,
      width: AppSizes.s20,
      height: AppSizes.s20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected
            ? colors.textPrimary.withValues(alpha: AppOpacity.frostedTile)
            : null,
        border: Border.all(color: colors.borderMedium, width: AppSizes.s1),
      ),
      child: isSelected ? AppGlyph(AppIcons.check, size: AppSizes.s16) : null,
    );
  }
}
