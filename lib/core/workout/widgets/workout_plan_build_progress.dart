import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';

class WorkoutPlanBuildProgress extends StatelessWidget {
  const WorkoutPlanBuildProgress({super.key, required this.progress});

  final WorkoutPlanBuildProgressItem progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      liveRegion: true,
      label:
          '${progress.stepLabel}, ${progress.percentLabel}. '
          '${progress.timeLabel}',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    progress.stepLabel,
                    style: AppTypography.bodySmallSemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Text(
                  progress.percentLabel,
                  style: AppTypography.bodySmallSemiBold.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            AppProgressBar(
              animated: true,
              progress: progress.fraction,
              height: AppSizes.s8,
              trackColor: colors.backgroundElevated,
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text(
                  progress.stepCountLabel,
                  style: AppTypography.bodyXSmallRegular.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    progress.timeLabel,
                    textAlign: TextAlign.end,
                    style: AppTypography.bodyXSmallRegular.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
