import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FlowDayDetail extends StatelessWidget {
  const FlowDayDetail({
    super.key,
    required this.title,
    required this.scoreLabel,
    required this.score,
    required this.pillars,
  });

  final String title;
  final String scoreLabel;
  final int score;
  final List<FlowScorePillar> pillars;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppShapes.decoration(
        color: colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedValueText(
                      value: title,
                      style: AppTypography.bodySmallSemiBold.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      scoreLabel,
                      style: AppTypography.captionMedium.copyWith(
                        color: colors.textSubtle,
                      ),
                    ),
                  ],
                ),
              ),
              RollingText(
                text: '$score',
                style: AppTypography.bodyXLargeBold.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          for (var row = 0; row < pillars.length; row += 2) ...[
            if (row > 0) SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: _DayPillar(pillar: pillars[row])),
                SizedBox(width: AppSpacing.xl),
                Expanded(
                  child: row + 1 < pillars.length
                      ? _DayPillar(pillar: pillars[row + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DayPillar extends StatelessWidget {
  const _DayPillar({required this.pillar});

  final FlowScorePillar pillar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppGlyph(
              pillar.icon,
              size: AppIconSizes.sm,
              color: colors.primaryAlt,
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                pillar.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            RollingText(
              text: '${pillar.percent}%',
              duration: AppMotion.stepper,
              style: AppTypography.captionSemiBold.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        AppProgressBar(
          progress: pillar.fraction,
          height: AppSizes.s4,
          animated: true,
        ),
      ],
    );
  }
}
