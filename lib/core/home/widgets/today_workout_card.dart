import 'package:flutter/material.dart';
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
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/widgets/difficulty_bolts.dart';
import 'package:floww/core/workout/widgets/workout_meta_pill.dart';
import 'package:floww/core/workout/widgets/workout_split_card.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class TodayWorkoutCard extends StatelessWidget {
  const TodayWorkoutCard({
    super.key,
    this.workout,
    this.completed,
    this.restDay,
    this.needsProgram = false,
    this.hasTrainedBefore = false,
    this.onStartWorkout,
    this.onOpenPrograms,
    this.onViewSummary,
  });

  final WorkoutRecommendation? workout;
  final CompletedWorkout? completed;
  final RestDaySummary? restDay;
  final bool needsProgram;
  final bool hasTrainedBefore;
  final VoidCallback? onStartWorkout;
  final VoidCallback? onOpenPrograms;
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

    final restDay = this.restDay;
    if (workout == null && restDay != null) {
      return _RestDayCard(restDay: restDay, onStartWorkout: onStartWorkout);
    }

    if (workout == null && needsProgram) {
      return _NoProgramCard(onOpenPrograms: onOpenPrograms);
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
              message: hasTrainedBefore
                  ? 'No workout planned today. Start one whenever you are ready.'
                  : 'No workout planned yet. Start your first session now.',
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
      return WorkoutSplitCard(
        imageUrl: workout.imageUrl,
        onTap: onStartWorkout,
        isHighlighted: true,
        eyebrow: WorkoutSplitCardEyebrow(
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

    return WorkoutSplitCard(
      imageUrl: workout.imageUrl,
      onTap: onStartWorkout,
      eyebrow: WorkoutSplitCardEyebrow(label: workout.eyebrowLabel),
      title: workout.title,
      details: _PlannedWorkoutDetails(workout: workout),
      action: BrightActionButton(
        label: workout.actionLabel,
        icon: AppIcons.play,
        onPressed: onStartWorkout,
      ),
    );
  }
}

class _RestDayCard extends StatelessWidget {
  const _RestDayCard({required this.restDay, this.onStartWorkout});

  final RestDaySummary restDay;
  final VoidCallback? onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardHeader(title: "Today's Workout"),
          SizedBox(height: AppSpacing.xl),
          HomeCardEmptyState(
            icon: AppIcons.sleep,
            title: 'Rest day',
            message: restDay.message,
            buttonText: restDay.actionLabel,
            isSecondaryAction: true,
            onPressed: onStartWorkout,
          ),
        ],
      ),
    );
  }
}

class _NoProgramCard extends StatelessWidget {
  const _NoProgramCard({this.onOpenPrograms});

  final VoidCallback? onOpenPrograms;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardHeader(title: "Today's Workout"),
          SizedBox(height: AppSpacing.xl),
          HomeCardEmptyState(
            icon: AppIcons.running,
            title: 'No program running',
            message: 'Go to Programs and start one to get a workout for today.',
            buttonText: 'GO TO PROGRAMS',
            onPressed: onOpenPrograms,
          ),
        ],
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
    return WorkoutSplitCard(
      imageUrl: completed.imageUrl,
      onTap: onViewSummary,
      eyebrow: WorkoutSplitCardEyebrow(
        label: completed.completedLabel.toUpperCase(),
        icon: AppIcons.check,
      ),
      title: completed.title,
      fillsDetails: true,
      details: _CompletedWorkoutDetails(completed: completed),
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

class _CompletedWorkoutDetails extends StatelessWidget {
  const _CompletedWorkoutDetails({required this.completed});

  final CompletedWorkout completed;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _CompactStatRow(stats: completed.stats)),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        SliverFillRemaining(
          child: _CompletedWorkoutRecap(completed: completed),
        ),
      ],
    );
  }
}

class _CompletedWorkoutRecap extends StatelessWidget {
  const _CompletedWorkoutRecap({required this.completed});

  static const double _rowGap = AppSpacing.sm;

  final CompletedWorkout completed;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.bodySmallMedium;
    final rowHeight =
        (MediaQuery.textScalerOf(context).scale(style.fontSize!) *
                style.height!)
            .ceilToDouble();
    final exercises = completed.exercises;

    return LayoutBuilder(
      builder: (context, constraints) {
        final capacity =
            ((constraints.maxHeight + _rowGap) / (rowHeight + _rowGap)).floor();
        final overflows = exercises.length > capacity;
        final shown = overflows && capacity > 1
            ? capacity - 1
            : exercises.length;
        final rows = [
          for (final exercise in exercises.take(shown))
            _RecapRow(label: exercise.name, value: exercise.setsLabel),
          if (overflows && capacity > 1)
            _RecapRow(
              label: '+${exercises.length - shown} more',
              isMuted: true,
            ),
          for (final highlight in completed.highlights)
            _RecapRow(label: highlight, isMuted: true),
        ].take(capacity);

        return Column(
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) SizedBox(height: _rowGap),
              SizedBox(height: rowHeight, child: row),
            ],
          ],
        );
      },
    );
  }
}

class _RecapRow extends StatelessWidget {
  const _RecapRow({required this.label, this.value, this.isMuted = false});

  final String label;
  final String? value;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = this.value;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmallMedium.copyWith(
              color: isMuted ? colors.textSecondary : colors.textPrimary,
            ),
          ),
        ),
        if (value != null) ...[
          SizedBox(width: AppSpacing.md),
          Text(
            value,
            style: AppTypography.bodySmallMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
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
