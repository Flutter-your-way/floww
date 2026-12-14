import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/core/home/widgets/home_card_empty_state.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/widgets/difficulty_bolts.dart';
import 'package:floww/core/workout/widgets/hero_title_text.dart';
import 'package:floww/core/workout/widgets/workout_meta_pill.dart';
import 'package:floww/core/workout/widgets/workout_photo_badge.dart';
import 'package:floww/core/workout/widgets/workout_hero_photo.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/config/widgets/images/remote_image.dart';

class TodayWorkoutCard extends StatelessWidget {
  const TodayWorkoutCard({
    super.key,
    this.workout,
    this.completed,
    this.onStartWorkout,
    this.onViewSummary,
  });

  final WorkoutRecommendation? workout;
  final CompletedWorkout? completed;
  final VoidCallback? onStartWorkout;
  final VoidCallback? onViewSummary;

  @override
  Widget build(BuildContext context) {
    final workout = this.workout;
    final completed = this.completed;

    if (completed != null) {
      return _CompletedWorkoutCard(
        completed: completed,
        onViewSummary: onViewSummary,
      );
    }

    if (workout == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CardHeader(title: "Today's Workout"),
            SizedBox(height: AppSpacing.xl),
            HomeCardEmptyState(
              icon: AppIcons.running,
              message: 'No workout planned yet. Start your first session now.',
              buttonText: 'START WORKOUT',
              buttonIcon: AppIcons.play,
              onPressed: onStartWorkout,
            ),
          ],
        ),
      );
    }

    final active = workout.active;

    if (active != null) {
      return _WorkoutPhotoShell(
        imageUrl: workout.imageUrl,
        onTap: onStartWorkout,
        isHighlighted: true,
        eyebrow: _WorkoutEyebrowRow(
          label: active.statusLabel.toUpperCase(),
          icon: AppIcons.play,
        ),
        title: workout.title,
        details: _ActiveWorkoutDetails(active: active),
        action: BrightActionButton(
          label: 'RESUME WORKOUT',
          icon: AppIcons.play,
          onPressed: onStartWorkout,
        ),
      );
    }

    return _WorkoutPhotoShell(
      imageUrl: workout.imageUrl,
      onTap: onStartWorkout,
      photoBadge: const WorkoutPhotoBadge(label: 'WAVE pick', showsWave: true),
      eyebrow: const _WorkoutEyebrowRow(label: "TODAY'S WORKOUT"),
      title: workout.title,
      details: _PlannedWorkoutDetails(workout: workout),
      action: BrightActionButton(
        label: 'START WORKOUT',
        icon: AppIcons.play,
        onPressed: onStartWorkout,
      ),
    );
  }
}

class _WorkoutPhotoShell extends StatelessWidget {
  const _WorkoutPhotoShell({
    required this.imageUrl,
    required this.eyebrow,
    required this.title,
    required this.details,
    required this.action,
    this.photoBadge,
    this.onTap,
    this.isHighlighted = false,
  });

  static const double _photoWidth = AppSizes.s128;
  static const double _cardHeight = AppSizes.s240 + AppSpacing.xl;

  final String? imageUrl;
  final Widget eyebrow;
  final String title;
  final Widget details;
  final Widget action;
  final Widget? photoBadge;
  final VoidCallback? onTap;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(AppRadius.xl2);
    final photoBadge = this.photoBadge;

    return PressScale(
      onTap: onTap,
      child: Container(
        height: _cardHeight,
        clipBehavior: Clip.antiAlias,
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: borderRadius,
        ),
        foregroundDecoration: AppShapes.decoration(
          borderRadius: borderRadius,
          side: BorderSide(
            color: isHighlighted ? colors.primary : colors.borderSubtle,
            width: isHighlighted ? AppSizes.s2 : AppSizes.s1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: _photoWidth,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RemoteImage(
                    url: imageUrl,
                    alignment: WorkoutHeroPhoto.subjectFocus,
                    fallbackIcon: AppIcons.workouts,
                    fallbackIconSize: AppSizes.s40,
                  ),
                  if (photoBadge != null)
                    Positioned(
                      left: AppSpacing.md,
                      top: AppSpacing.md,
                      child: photoBadge,
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                      child: eyebrow,
                    ),
                    SizedBox(height: AppSpacing.md),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                      child: _WorkoutHeading(title: title),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                          vertical: AppSpacing.lg,
                        ),
                        child: details,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                      child: action,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannedWorkoutDetails extends StatelessWidget {
  const _PlannedWorkoutDetails({required this.workout});

  final WorkoutRecommendation workout;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              WorkoutMetaPill(
                icon: AppIcons.timer,
                label: workout.durationLabel,
              ),
              SizedBox(width: AppSpacing.md),
              WorkoutMetaPill(
                leading: workout.intensityLevel > 0
                    ? DifficultyBolts(
                        count: workout.intensityLevel,
                        size: AppSizes.s12,
                      )
                    : null,
                icon: AppIcons.bolt,
                label: workout.intensityLabel,
              ),
            ],
          ),
        ),
        if (workout.reasons.isNotEmpty) ...[
          SizedBox(height: AppSpacing.lg),
          _WaveNoteLine(lines: workout.reasons),
        ],
      ],
    );
  }
}

class _ActiveWorkoutDetails extends StatelessWidget {
  const _ActiveWorkoutDetails({required this.active});

  final ActiveWorkoutSummary active;

  @override
  Widget build(BuildContext context) {
    final nextTitle = active.nextTitle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          active.positionLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodySmallMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        _ActiveProgressRow(active: active),
        if (nextTitle != null) ...[
          SizedBox(height: AppSpacing.md),
          _UpNextLine(title: nextTitle, detail: active.nextDetail),
        ],
      ],
    );
  }
}

class _CompletedWorkoutCard extends StatelessWidget {
  const _CompletedWorkoutCard({required this.completed, this.onViewSummary});

  final CompletedWorkout completed;
  final VoidCallback? onViewSummary;

  @override
  Widget build(BuildContext context) {
    return _WorkoutPhotoShell(
      imageUrl: completed.imageUrl,
      onTap: onViewSummary,
      eyebrow: _WorkoutEyebrowRow(
        label: completed.completedLabel.toUpperCase(),
        icon: AppIcons.check,
      ),
      title: completed.title,
      details: _CompactStatRow(stats: completed.stats),
      action: PillButton(
        variant: PillButtonVariant.outline,
        width: double.infinity,
        height: AppSizes.s40,
        label: 'VIEW SUMMARY',
        icon: AppIcons.insight,
        iconColor: context.colors.textPrimary,
        labelStyle: AppTypography.bodySmallSemiBold,
        onPressed: onViewSummary,
      ),
    );
  }
}

class _WorkoutEyebrowRow extends StatelessWidget {
  const _WorkoutEyebrowRow({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = this.icon;

    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: AppSizes.s16,
            height: AppSizes.s16,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            child: AppGlyph(
              icon,
              size: AppSizes.s12,
              color: colors.backgroundPrimary,
            ),
          ),
          SizedBox(width: AppSpacing.sm),
        ],
        Expanded(child: _WorkoutEyebrow(label: label)),
      ],
    );
  }
}

class _CompactStatRow extends StatelessWidget {
  const _CompactStatRow({required this.stats});

  final List<CompletedWorkoutStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final stat in stats) ...[
          if (stat != stats.first) ...[
            Container(
              width: AppSizes.s1,
              height: AppSizes.s28,
              color: context.colors.borderSubtle,
            ),
            SizedBox(width: AppSpacing.md),
          ],
          Expanded(child: _CompactStat(stat: stat)),
        ],
      ],
    );
  }
}

class _CompactStat extends StatelessWidget {
  const _CompactStat({required this.stat});

  final CompletedWorkoutStat stat;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: stat.value,
                  style: AppTypography.bodyLargeBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: ' ${stat.unit}',
                  style: AppTypography.bodyXSmallMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            maxLines: 1,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          stat.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _WorkoutHeading extends StatelessWidget {
  const _WorkoutHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return HeroTitleText(
      text: title.toUpperCase(),
      maxLines: 2,
      style: AppTypography.heroTitle.copyWith(
        color: context.colors.textPrimary,
      ),
    );
  }
}

class _WaveNoteLine extends StatelessWidget {
  const _WaveNoteLine({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WaveAvatarBadge(size: AppSizes.s20, contained: true),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            lines.join('  ·  '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkoutEyebrow extends StatelessWidget {
  const _WorkoutEyebrow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.bodySmallExtraBold.copyWith(
        color: context.colors.primary,
      ),
    );
  }
}

class _ActiveProgressRow extends StatelessWidget {
  const _ActiveProgressRow({required this.active});

  final ActiveWorkoutSummary active;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppProgressBar(
          progress: active.progress,
          height: AppSizes.s6,
          trackColor: colors.borderSubtle,
          animated: true,
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Text(
                active.progressLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySmallMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              active.percentLabel,
              style: AppTypography.bodySmallSemiBold.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UpNextLine extends StatelessWidget {
  const _UpNextLine({required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final detail = this.detail;
    final secondary = context.textTheme.bodySmall?.copyWith(
      color: colors.textSecondary,
    );

    return Row(
      children: [
        AppGlyph(AppIcons.skip, size: AppIconSizes.sm, color: colors.primary),
        SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Up next  ', style: secondary),
                TextSpan(
                  text: title,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                if (detail != null)
                  TextSpan(text: '  ·  $detail', style: secondary),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
