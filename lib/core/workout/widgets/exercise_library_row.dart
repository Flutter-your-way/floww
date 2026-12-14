import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';

class ExerciseLibraryRow extends StatelessWidget {
  const ExerciseLibraryRow({
    super.key,
    required this.exercise,
    this.onOpen,
    this.onToggleSaved,
    this.fallbackIcon = AppIcons.workouts,
  });

  final ExerciseRowItem exercise;
  final IconData fallbackIcon;
  final VoidCallback? onOpen;
  final VoidCallback? onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isSaved = exercise.isSaved;
    final badge = exercise.badge;
    final onToggleSaved = this.onToggleSaved;

    return GestureDetector(
      onTap: onOpen,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          AppPhotoTile(
            url: exercise.imageUrl,
            fallbackIcon: fallbackIcon,
            size: AppSizes.s64,
            radius: AppRadius.md,
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodyLarge,
                      ),
                    ),
                    if (exercise.isCustom) ...[
                      SizedBox(width: AppSpacing.md),
                      const _RowTag(label: 'CUSTOM'),
                    ],
                  ],
                ),
                SizedBox(height: AppSpacing.xxs),
                Row(
                  children: [
                    if (badge != null) ...[
                      _RowTag(label: badge.toUpperCase()),
                      SizedBox(width: AppSpacing.sm),
                    ],
                    Flexible(
                      child: Text(
                        exercise.detailLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (exercise.isCautioned) ...[
            SizedBox(width: AppSpacing.md),
            AppGlyph(
              AppIcons.shield,
              size: AppIconSizes.md,
              color: colors.warning,
            ),
          ],
          SizedBox(width: AppSpacing.md),
          if (onToggleSaved == null)
            AppGlyph(
              AppIcons.chevronRight,
              size: AppIconSizes.md,
              color: colors.textTertiary,
            )
          else
            GestureDetector(
              onTap: onToggleSaved,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: AppSizes.s40,
                height: AppSizes.s40,
                alignment: Alignment.center,
                decoration: AppShapes.decoration(
                  color: isSaved
                      ? colors.bgTinted
                      : colors.textPrimary.withValues(
                          alpha: AppOpacity.frostedTile,
                        ),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: BorderSide(
                    color: isSaved ? colors.primary : colors.borderSubtle,
                    width: AppSizes.s1,
                  ),
                ),
                child: AppGlyph(
                  AppIcons.skillLevel,
                  size: AppIconSizes.md,
                  color: isSaved ? colors.primaryAlt : colors.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RowTag extends StatelessWidget {
  const _RowTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: AppShapes.decoration(
        color: colors.bgTinted,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: AppTypography.captionSemiBold.copyWith(color: colors.primaryAlt),
      ),
    );
  }
}
