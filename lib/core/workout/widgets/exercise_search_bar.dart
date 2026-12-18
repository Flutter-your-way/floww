import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class ExerciseSearchBar extends StatelessWidget {
  const ExerciseSearchBar({
    super.key,
    required this.hint,
    required this.onChanged,
    this.onCreate,
    this.onFilter,
    this.filterCount = 0,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback? onCreate;
  final VoidCallback? onFilter;
  final int filterCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onCreate = this.onCreate;
    final onFilter = this.onFilter;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: AppSizes.s56,
            padding: EdgeInsets.only(
              left: AppSpacing.xl,
              right: onFilter == null ? AppSpacing.xl : AppSpacing.md,
            ),
            decoration: AppShapes.decoration(
              color: colors.backgroundSecondary.withValues(
                alpha: AppOpacity.frostedCard,
              ),
              borderRadius: BorderRadius.circular(AppRadius.full),
              side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
            ),
            child: Row(
              children: [
                AppGlyph(
                  AppIcons.search,
                  size: AppIconSizes.lg,
                  color: colors.textSecondary,
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: TextField(
                    onChanged: onChanged,
                    style: context.textTheme.bodyLarge,
                    cursorColor: colors.primary,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      hintText: hint,
                      hintStyle: context.textTheme.bodyLarge?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
                if (onFilter != null) ...[
                  SizedBox(width: AppSpacing.md),
                  _FilterButton(count: filterCount, onTap: onFilter),
                ],
              ],
            ),
          ),
        ),
        if (onCreate != null) ...[
          SizedBox(width: AppSpacing.lg),
          PressScale(
            onTap: onCreate,
            child: Container(
              width: AppSizes.s48,
              height: AppSizes.s48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.bgTinted,
                shape: BoxShape.circle,
                border: Border.all(color: colors.primary, width: AppSizes.s1),
              ),
              child: AppGlyph(
                AppIcons.plus,
                size: AppIconSizes.md,
                color: colors.primaryAlt,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isActive = count > 0;

    return PressScale(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: AppMotion.expand,
            width: AppSizes.s40,
            height: AppSizes.s40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? colors.primaryAlt : colors.borderSubtle,
            ),
            child: AppGlyph(
              AppIcons.filter,
              size: AppIconSizes.sm,
              color: isActive ? colors.backgroundPrimary : colors.textSecondary,
              monochrome: true,
            ),
          ),
          if (isActive)
            Positioned(
              top: -AppSpacing.xxs,
              right: -AppSpacing.xxs,
              child: Container(
                width: AppSizes.s18,
                height: AppSizes.s18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.backgroundPrimary,
                  border: Border.all(color: colors.primary, width: AppSizes.s1),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.captionSemiBold.copyWith(
                    color: colors.primaryAlt,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
