import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/gym/models/gym_placement_view_data.dart';

class GymPlacementProgress extends StatelessWidget {
  const GymPlacementProgress({
    super.key,
    required this.summary,
    required this.note,
  });

  final GymPlacementSummary summary;
  final String note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final nextTitle = summary.nextTitle;
    final progressLabel = summary.progressLabel;
    final progress = summary.progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (nextTitle != null && progressLabel != null && progress != null) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                nextTitle,
                style: AppTypography.labelMediumSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  progressLabel,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          AppProgressBar(progress: progress, animated: true, smooth: true),
        ] else
          Text(
            summary.detail,
            style: AppTypography.labelMediumSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        SizedBox(height: AppSpacing.lg),
        Text(
          note,
          style: AppTypography.bodySmallMedium.copyWith(
            color: colors.textSubtle,
          ),
        ),
      ],
    );
  }
}
