import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_chip.dart';
import 'package:floww/config/constants/app_icons.dart';

class WorkoutLevelReportCard extends StatelessWidget {
  const WorkoutLevelReportCard({
    super.key,
    required this.program,
    required this.report,
    this.onLevelUp,
    this.onSecondaryAction,
  });

  final WorkoutProgramProgressItem program;
  final WorkoutLevelReportItem report;
  final VoidCallback? onLevelUp;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final actionLabel = report.actionLabel;
    final currentLabel = report.currentLabel;
    final targetLabel = report.targetLabel;
    final secondaryActionLabel = report.secondaryActionLabel;
    final onSecondaryAction = this.onSecondaryAction;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  program.programName,
                  style: AppTypography.heading4SemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              WorkoutChip(
                label: report.levelLabel,
                tone: report.isReady
                    ? WorkoutChipTone.accent
                    : WorkoutChipTone.muted,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            program.scheduleLabel,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          for (final period in program.periods) ...[
            SizedBox(height: AppSpacing.xl),
            _LevelPeriodRow(period: period),
          ],
          SizedBox(height: AppSpacing.xl),
          Text(
            report.verdictTitle,
            style: AppTypography.labelLargeSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
          if (currentLabel != null) ...[
            SizedBox(height: AppSpacing.md),
            Text(
              currentLabel,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: colors.primaryAlt,
              ),
            ),
          ],
          if (targetLabel != null) ...[
            SizedBox(height: AppSpacing.xs),
            Text(
              targetLabel,
              style: AppTypography.labelMediumSemiBold.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
          SizedBox(height: AppSpacing.md),
          Text(
            report.verdictMessage,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          if (actionLabel != null && onLevelUp != null) ...[
            SizedBox(height: AppSpacing.xl),
            PillButton(
              height: AppSizes.s44,
              label: actionLabel,
              icon: AppIcons.trendUp,
              iconSize: AppIconSizes.sm,
              onPressed: onLevelUp,
            ),
          ],
          if (secondaryActionLabel != null && onSecondaryAction != null) ...[
            SizedBox(height: AppSpacing.md),
            PillButton(
              variant: PillButtonVariant.outline,
              height: AppSizes.s44,
              label: secondaryActionLabel,
              icon: AppIcons.program,
              onPressed: onSecondaryAction,
            ),
          ],
        ],
      ),
    );
  }
}

class _LevelPeriodRow extends StatelessWidget {
  const _LevelPeriodRow({required this.period});

  final WorkoutLevelPeriodItem period;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final progress = period.progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                period.label,
                style: AppTypography.labelLargeSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            Text(
              period.sessionsLabel,
              style: AppTypography.captionSemiBold.copyWith(
                color: colors.primaryAlt,
              ),
            ),
          ],
        ),
        if (progress != null) ...[
          SizedBox(height: AppSpacing.md),
          AppProgressBar(progress: progress, trackColor: colors.borderSubtle),
        ],
        SizedBox(height: AppSpacing.md),
        Text(
          period.detailLabel,
          style: AppTypography.bodySmallRegularTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
