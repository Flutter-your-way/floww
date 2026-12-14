import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/app_icon_tile.dart';
import 'package:floww/config/widgets/chips/app_trend_pill.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/health/view_models/health_metric_detail_view_model.dart';

class HealthMetricHeadline extends StatelessWidget {
  const HealthMetricHeadline({
    super.key,
    required this.icon,
    required this.value,
    required this.unit,
    required this.dateLabel,
    required this.sourceLabel,
    required this.hasChange,
    required this.changeIcon,
    required this.changeLabel,
    required this.changeCaption,
    required this.insights,
    this.isImproving,
  });

  final IconData icon;
  final String value;
  final String unit;
  final String dateLabel;
  final String sourceLabel;
  final bool hasChange;
  final IconData changeIcon;
  final String changeLabel;
  final String changeCaption;
  final List<HealthMetricInsight> insights;
  final bool? isImproving;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final changeColor = switch (isImproving) {
      true => colors.success,
      false => colors.destructive,
      null => colors.textSecondary,
    };

    return AppCard(
      variant: AppCardVariant.glow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconTile(
                icon: icon,
                size: AppSizes.s40,
                iconSize: AppIconSizes.sm,
              ),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  dateLabel,
                  style: AppTypography.bodySmallSemiBold.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: context.textTheme.displayMedium),
              if (unit.isNotEmpty) ...[
                SizedBox(width: AppSpacing.sm),
                Text(
                  unit,
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (hasChange) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Flexible(
                  child: AppTrendPill(
                    icon: changeIcon,
                    label: changeLabel,
                    color: changeColor,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Text(
                  changeCaption,
                  style: AppTypography.captionMedium.copyWith(
                    color: colors.textSubtle,
                  ),
                ),
              ],
            ),
          ],
          if (insights.isNotEmpty) ...[
            SizedBox(height: AppSpacing.xl),
            Divider(
              height: AppSizes.s1,
              thickness: AppSizes.s1,
              color: colors.borderSubtle,
            ),
            for (final insight in insights) ...[
              SizedBox(height: AppSpacing.lg),
              HealthMetricInsightRow(insight: insight),
            ],
          ],
          SizedBox(height: AppSpacing.xl),
          Text(
            sourceLabel,
            style: AppTypography.captionMediumSmall.copyWith(
              color: colors.textFaint,
            ),
          ),
        ],
      ),
    );
  }
}

class HealthMetricInsightRow extends StatelessWidget {
  const HealthMetricInsightRow({super.key, required this.insight});

  final HealthMetricInsight insight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppGlyph(insight.icon, size: AppIconSizes.sm),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            insight.label,
            style: AppTypography.bodySmallMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
