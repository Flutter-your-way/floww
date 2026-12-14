import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class ExercisePickerRow extends StatelessWidget {
  const ExercisePickerRow({super.key, required this.exercise, this.onTap});

  final AddExercisePickerItem exercise;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSelected = exercise.isSelected;

    return PressScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        decoration: AppShapes.decoration(
          color: isSelected ? colors.bgTinted : colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: isSelected
              ? BorderSide(color: colors.primary, width: AppSizes.s1)
              : BorderSide.none,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    exercise.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelMediumSemiBold.copyWith(
                      color: isSelected
                          ? colors.primaryAlt
                          : colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    exercise.detailLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyXSmallMedium.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (exercise.isSaved) ...[
              SizedBox(width: AppSpacing.md),
              AppGlyph(
                AppIcons.skillLevel,
                size: AppIconSizes.sm,
                color: colors.primaryAlt,
              ),
            ],
            if (exercise.isCustom) ...[
              SizedBox(width: AppSpacing.md),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: AppShapes.decoration(
                  color: colors.backgroundElevated,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: Text(
                  'CUSTOM',
                  style: AppTypography.captionSemiBold.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
            SizedBox(width: AppSpacing.md),
            Container(
              width: AppSizes.s20,
              height: AppSizes.s20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colors.tint : colors.backgroundElevated,
                border: Border.all(
                  color: isSelected ? colors.primary : colors.borderSubtle,
                  width: AppSizes.s2,
                ),
              ),
              child: isSelected
                  ? AppGlyph(
                      AppIcons.check,
                      size: AppIconSizes.xs,
                      color: colors.primary,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
