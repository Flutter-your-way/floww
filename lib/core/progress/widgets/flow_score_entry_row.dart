import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';

class FlowScoreEntryRow extends StatelessWidget {
  const FlowScoreEntryRow({
    super.key,
    required this.entry,
    required this.inactiveLabel,
  });

  final FlowScoreEntry entry;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedValueText(
                  value: entry.label,
                  style: AppTypography.bodySmallSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                AnimatedValueText(
                  value: entry.caption,
                  style: AppTypography.captionMedium.copyWith(
                    color: colors.textSubtle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 3,
            child: entry.isActive
                ? AppProgressBar(progress: entry.fraction, animated: true)
                : Text(
                    inactiveLabel,
                    textAlign: TextAlign.end,
                    style: AppTypography.captionMedium.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
          ),
          SizedBox(width: AppSpacing.lg),
          SizedBox(
            width: AppSizes.s32,
            child: Align(
              alignment: Alignment.centerRight,
              child: RollingText(
                text: entry.isActive ? '${entry.score}' : '–',
                style: AppTypography.bodyMediumBold.copyWith(
                  color: entry.isActive ? colors.textPrimary : colors.textFaint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
