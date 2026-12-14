import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_count_text.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/chips/app_trend_pill.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/config/constants/app_icons.dart';

class FlowScoreReportHero extends StatelessWidget {
  const FlowScoreReportHero({
    super.key,
    required this.title,
    required this.score,
    required this.deltaLabel,
    required this.hasDelta,
    required this.isImproving,
    required this.previousLabel,
    required this.consistencyLabel,
    required this.consistencyValue,
    required this.consistencyPercent,
    required this.consistency,
  });

  final String title;
  final int score;
  final String deltaLabel;
  final bool hasDelta;
  final bool isImproving;
  final String previousLabel;
  final String consistencyLabel;
  final String consistencyValue;
  final String consistencyPercent;
  final double consistency;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTypography.bodySmallSemiBold.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedCountText(
                value: score,
                style: AppTypography.bodyXXXLargeBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(width: AppSpacing.lg),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _FlowDeltaPill(
                    label: deltaLabel,
                    hasDelta: hasDelta,
                    isImproving: isImproving,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          AnimatedValueText(
            value: previousLabel,
            style: AppTypography.captionMedium.copyWith(
              color: colors.textSubtle,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  consistencyLabel,
                  style: AppTypography.bodySmallSemiBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              RollingText(
                text: consistencyPercent,
                style: AppTypography.bodySmallBoldTight.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          AppProgressBar(
            progress: consistency,
            height: AppSizes.s8,
            animated: true,
          ),
          SizedBox(height: AppSpacing.md),
          AnimatedValueText(
            value: consistencyValue,
            style: AppTypography.captionMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FlowDeltaPill extends StatelessWidget {
  const _FlowDeltaPill({
    required this.label,
    required this.hasDelta,
    required this.isImproving,
  });

  final String label;
  final bool hasDelta;
  final bool isImproving;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = !hasDelta
        ? colors.textSecondary
        : isImproving
        ? colors.primary
        : colors.accentOrange;
    final icon = !hasDelta
        ? AppIcons.insight
        : isImproving
        ? AppIcons.trendUp
        : AppIcons.trendDown;

    return AppTrendPill(icon: icon, label: label, color: color);
  }
}
