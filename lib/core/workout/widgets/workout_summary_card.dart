import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/images/app_photo_tile.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';
import 'package:floww/core/workout/widgets/workout_stat_tile.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class WorkoutSummaryCard extends StatelessWidget {
  const WorkoutSummaryCard({
    super.key,
    required this.summary,
    this.onInfo,
    this.onTap,
  });

  static const double _statRowHeight = AppSizes.s56;

  final WorkoutSummaryItem summary;
  final VoidCallback? onInfo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradients = context.gradients;
    final radius = BorderRadius.circular(AppRadius.xl);

    return AppCardPop(
      child: PressScale(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: AppShapes.decoration(
                  gradient: gradients.darkGlow.withOpacity(
                    AppOpacity.frostedCard,
                  ),
                  borderRadius: radius,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: AppShapes.decoration(
                  gradient: gradients.cardSheen.withOpacity(
                    AppOpacity.frostedCard,
                  ),
                  borderRadius: radius,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CardHeader(
                    title: 'Workout Summary',
                    onTap: onInfo,
                    icon: AppIcons.bolt,
                    iconColor: colors.textPrimary,
                    titleStyle: AppTypography.heading4SemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                    titleTrailing: AppGlyph(
                      AppIcons.info,
                      size: AppIconSizes.sm,
                      color: colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _WorkoutIdentityRow(summary: summary),
                  SizedBox(height: AppSpacing.xl),
                  _StatRow(
                    stats: summary.stats.take(2).toList(),
                    alignment: CrossAxisAlignment.start,
                  ),
                  Container(height: AppSizes.s1, color: colors.borderMedium),
                  _StatRow(
                    stats: summary.stats.skip(2).toList(),
                    alignment: CrossAxisAlignment.end,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutIdentityRow extends StatelessWidget {
  const _WorkoutIdentityRow({required this.summary});

  final WorkoutSummaryItem summary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final imageUrl = summary.imageUrl;

    return Row(
      children: [
        if (imageUrl != null)
          AppPhotoTile(url: imageUrl, fallbackIcon: AppIcons.workouts)
        else
          Container(
            width: AppSizes.s48,
            height: AppSizes.s48,
            alignment: Alignment.center,
            decoration: AppShapes.decoration(
              color: colors.bgTinted,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: AppGlyph(
              AppIcons.workouts,
              size: AppIconSizes.lg,
              color: colors.primaryAlt,
            ),
          ),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: AppSizes.s8,
                    height: AppSizes.s8,
                    decoration: AppShapes.decoration(
                      color: colors.fiberAccent,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      shadows: [
                        BoxShadow(
                          color: colors.fiberAccent,
                          blurRadius: AppSizes.s8,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      summary.exercisesLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmallRegularTight.copyWith(
                        color: colors.primaryAlt,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  AppGlyph(
                    AppIcons.bolt,
                    size: AppIconSizes.xs,
                    color: colors.primaryAlt,
                  ),
                  Flexible(
                    child: Text(
                      summary.flowPointsLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.captionSemiBold.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        WorkoutChip(
          label: summary.statusLabel,
          icon: summary.isCompleted ? AppIcons.check : null,
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stats, required this.alignment});

  final List<WorkoutStatItem> stats;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: WorkoutSummaryCard._statRowHeight,
      child: Row(
        crossAxisAlignment: alignment,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0) ...[
              SizedBox(width: AppSpacing.xl),
              Container(
                width: AppSizes.s1,
                height: WorkoutSummaryCard._statRowHeight,
                color: context.colors.borderMedium,
              ),
              SizedBox(width: AppSpacing.xl),
            ],
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: WorkoutStatTile(stat: stats[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
