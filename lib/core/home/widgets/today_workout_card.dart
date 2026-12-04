import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_images.dart';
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
      return _WorkoutPhotoShell(
        imageUrl: completed.imageUrl,
        onTap: onViewSummary,
        topLeading: _WorkoutEyebrow(
          label: completed.completedLabel.toUpperCase(),
        ),
        badge: const WorkoutPhotoBadge(
          label: 'Completed',
          icon: Icons.check_rounded,
        ),
        child: _CompletedWorkoutBody(
          completed: completed,
          onViewSummary: onViewSummary,
        ),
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
              iconAsset: AppImages.runIcon,
              message: 'No workout planned yet. Start your first session now.',
              buttonText: 'START WORKOUT',
              buttonIcon: Icons.play_arrow_rounded,
              onPressed: onStartWorkout,
            ),
          ],
        ),
      );
    }

    final active = workout.active;

    return _WorkoutPhotoShell(
      imageUrl: workout.imageUrl,
      onTap: onStartWorkout,
      isHighlighted: active != null,
      topLeading: _WorkoutEyebrow(
        label: active == null
            ? "TODAY'S WORKOUT"
            : active.positionLabel.toUpperCase(),
      ),
      badge: active == null
          ? const WorkoutPhotoBadge(label: 'WAVE pick', showsWave: true)
          : WorkoutPhotoBadge(
              label: active.statusLabel,
              icon: Icons.play_arrow_rounded,
            ),
      child: active == null
          ? _PlannedWorkoutBody(
              workout: workout,
              onStartWorkout: onStartWorkout,
            )
          : _ActiveWorkoutBody(
              workout: workout,
              active: active,
              onResume: onStartWorkout,
            ),
    );
  }
}

class _WorkoutPhotoShell extends StatelessWidget {
  const _WorkoutPhotoShell({
    required this.imageUrl,
    required this.badge,
    required this.child,
    this.topLeading,
    this.onTap,
    this.isHighlighted = false,
  });

  final String? imageUrl;
  final Widget badge;
  final Widget? topLeading;
  final Widget child;
  final VoidCallback? onTap;
  final bool isHighlighted;

  static const Alignment _photoFocus = Alignment(0, 0.1);
  static const double _photoZoom = 1.14;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(AppRadius.xl2);

    return PressScale(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: AppShapes.decoration(
          color: colors.backgroundElevated,
          borderRadius: borderRadius,
        ),
        foregroundDecoration: AppShapes.decoration(
          borderRadius: borderRadius,
          side: BorderSide(
            color: isHighlighted ? colors.primary : colors.borderSubtle,
            width: isHighlighted ? AppSizes.s2 : AppSizes.s1,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Transform.scale(
                scale: _photoZoom,
                alignment: Alignment.bottomRight,
                child: RemoteImage(
                  url: imageUrl,
                  alignment: _photoFocus,
                  fallbackIcon: Icons.fitness_center,
                  fallbackIconSize: AppSizes.s40,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: context.gradients.cardPhotoScrim,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(AppSpacing.xl2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: AppSizes.s160),
                  child,
                ],
              ),
            ),
            if (topLeading case final leading?)
              Positioned(
                top: AppSpacing.lg,
                left: AppSpacing.xl2,
                height: AppSizes.s28,
                child: Align(alignment: Alignment.centerLeft, child: leading),
              ),
            Positioned(top: AppSpacing.lg, right: AppSpacing.lg, child: badge),
          ],
        ),
      ),
    );
  }
}

class _PlannedWorkoutBody extends StatelessWidget {
  const _PlannedWorkoutBody({required this.workout, this.onStartWorkout});

  final WorkoutRecommendation workout;
  final VoidCallback? onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WorkoutHeading(title: workout.title),
        SizedBox(height: AppSpacing.lg),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            WorkoutMetaPill(
              icon: Icons.access_time_rounded,
              label: workout.durationLabel,
            ),
            WorkoutMetaPill(
              leading: workout.intensityLevel > 0
                  ? DifficultyBolts(
                      count: workout.intensityLevel,
                      size: AppSizes.s12,
                    )
                  : null,
              icon: Icons.bolt_rounded,
              label: workout.intensityLabel,
            ),
          ],
        ),
        if (workout.reasons.isNotEmpty) ...[
          SizedBox(height: AppSpacing.lg),
          _WaveNoteLine(lines: workout.reasons),
        ],
        SizedBox(height: AppSpacing.lg),
        BrightActionButton(
          label: 'START WORKOUT',
          icon: Icons.play_arrow_rounded,
          onPressed: onStartWorkout,
        ),
      ],
    );
  }
}

class _ActiveWorkoutBody extends StatelessWidget {
  const _ActiveWorkoutBody({
    required this.workout,
    required this.active,
    this.onResume,
  });

  final WorkoutRecommendation workout;
  final ActiveWorkoutSummary active;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final nextTitle = active.nextTitle;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WorkoutHeading(title: workout.title),
        SizedBox(height: AppSpacing.xl),
        _ActiveProgressRow(active: active),
        if (nextTitle != null) ...[
          SizedBox(height: AppSpacing.md),
          _UpNextLine(title: nextTitle, detail: active.nextDetail),
        ],
        SizedBox(height: AppSpacing.lg),
        BrightActionButton(
          label: 'RESUME WORKOUT',
          icon: Icons.play_arrow_rounded,
          onPressed: onResume,
        ),
      ],
    );
  }
}

class _CompletedWorkoutBody extends StatelessWidget {
  const _CompletedWorkoutBody({required this.completed, this.onViewSummary});

  final CompletedWorkout completed;
  final VoidCallback? onViewSummary;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _WorkoutHeading(title: completed.title),
        SizedBox(height: AppSpacing.lg),
        _WorkoutStatStrip(stats: completed.stats),
        SizedBox(height: AppSpacing.lg),
        PillButton(
          variant: PillButtonVariant.outline,
          width: double.infinity,
          height: AppSizes.s44,
          label: 'VIEW SUMMARY',
          icon: Icons.insights,
          iconColor: context.colors.textPrimary,
          labelStyle: AppTypography.bodyMediumSemiBold,
          onPressed: onViewSummary,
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
      maxLines: 3,
      style: AppTypography.photoHeadline.copyWith(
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
        Icon(
          Icons.skip_next_rounded,
          size: AppSizes.s16,
          color: colors.primary,
        ),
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

class _WorkoutStatStrip extends StatelessWidget {
  const _WorkoutStatStrip({required this.stats});

  final List<CompletedWorkoutStat> stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: context.colors.scrim,
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: context.colors.borderSubtle,
          width: AppSizes.s1,
        ),
      ),
      child: Row(
        children: [
          for (final stat in stats) ...[
            if (stat != stats.first)
              Container(
                width: AppSizes.s1,
                height: AppSizes.s32,
                color: context.colors.borderSubtle,
              ),
            Expanded(child: _WorkoutStatTile(stat: stat)),
          ],
        ],
      ),
    );
  }
}

class _WorkoutStatTile extends StatelessWidget {
  const _WorkoutStatTile({required this.stat});

  final CompletedWorkoutStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                stat.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleLarge,
              ),
            ),
            SizedBox(width: AppSpacing.xs),
            Text(
              stat.unit,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          stat.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
