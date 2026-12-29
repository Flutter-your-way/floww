import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/images/remote_image.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/wave_logo_tile.dart';
import 'package:floww/core/workout/widgets/workout_hero_photo.dart';
import 'package:floww/core/workout/widgets/workout_meta_pill.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProgramRowCard extends StatelessWidget {
  const ProgramRowCard({
    super.key,
    required this.program,
    this.onTap,
    this.isLocked = false,
  });

  static const String premiumLabel = 'Premium';

  final ProgramItem program;
  final VoidCallback? onTap;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final card = AppCard(
      variant: program.isActive
          ? AppCardVariant.highlighted
          : AppCardVariant.plain,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProgramCover(program: program, isLocked: isLocked),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              top: AppSpacing.md,
              bottom: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (program.description.isNotEmpty) ...[
                  Text(
                    program.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmallRegularTight.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            program.metaLabel,
                            style: AppTypography.labelSmallMedium.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xxs),
                          Text(
                            program.scheduleLabel,
                            style: AppTypography.labelSmallMedium.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    for (var i = 0; i < program.weekdays.length; i++) ...[
                      if (i > 0) SizedBox(width: AppSpacing.xs),
                      _WeekdayDot(item: program.weekdays[i]),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;
    return PressScale(onTap: onTap, child: card);
  }
}

class _ProgramCover extends StatelessWidget {
  const _ProgramCover({required this.program, required this.isLocked});

  final ProgramItem program;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = program.badgeLabel;

    return ClipPath(
      clipper: ShapeBorderClipper(
        shape: AppShapes.border(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      child: SizedBox(
        height: AppSizes.s160,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RemoteImage(
              url: program.logo,
              alignment: WorkoutHeroPhoto.subjectFocus,
              fallbackIcon: AppIcons.workouts,
              fallbackIconSize: AppSizes.s40,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: context.gradients.cardPhotoScrim,
              ),
            ),
            Positioned(
              left: AppSpacing.xl,
              right: AppSpacing.xl,
              bottom: AppSpacing.lg,
              child: Row(
                children: [
                  if (program.isWave) ...[
                    const WaveLogoTile(size: AppSizes.s40),
                    SizedBox(width: AppSpacing.lg),
                  ],
                  Expanded(
                    child: Text(
                      program.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.heading4SemiBold.copyWith(
                        color: context.colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: AppSpacing.lg,
              right: AppSpacing.lg,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (badgeLabel != null)
                    WorkoutMetaPill(
                      label: badgeLabel,
                      color: context.colors.primaryAlt,
                    ),
                  if (isLocked) ...[
                    if (badgeLabel != null) SizedBox(width: AppSpacing.sm),
                    const WorkoutMetaPill(
                      label: ProgramRowCard.premiumLabel,
                      icon: AppIcons.lock,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayDot extends StatelessWidget {
  const _WeekdayDot({required this.item});

  final ProgramWeekdayItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: AppSizes.s20,
      height: AppSizes.s20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: item.isTraining ? colors.tintStrong : colors.backgroundSurface,
        border: Border.all(
          color: item.isTraining
              ? colors.borderAccent
              : colors.backgroundSurface,
          width: AppSizes.s1,
        ),
      ),
      child: Text(
        item.label,
        style: AppTypography.captionSemiBoldMicro.copyWith(
          color: item.isTraining ? colors.primaryAlt : colors.textDim,
        ),
      ),
    );
  }
}
