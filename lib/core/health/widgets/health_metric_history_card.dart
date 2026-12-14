import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/health/view_models/health_metric_detail_view_model.dart';

class HealthMetricHistoryCard extends StatelessWidget {
  const HealthMetricHistoryCard({
    super.key,
    required this.title,
    required this.caption,
    required this.rows,
    required this.canToggle,
    required this.toggleLabel,
    required this.onToggle,
  });

  final String title;
  final String caption;
  final List<HealthMetricHistoryRow> rows;
  final bool canToggle;
  final String toggleLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            titleStyle: context.textTheme.titleLarge,
            trailing: Text(
              caption,
              style: AppTypography.captionMedium.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          AnimatedSize(
            duration: AppMotion.expand,
            curve: AppMotion.expandCurve,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final row in rows) ...[
                  SizedBox(height: AppSpacing.xl),
                  HealthMetricHistoryRowTile(row: row),
                ],
              ],
            ),
          ),
          if (canToggle) ...[
            SizedBox(height: AppSpacing.xl2),
            PillButton(
              variant: PillButtonVariant.neutral,
              height: AppSizes.s40,
              label: toggleLabel,
              labelStyle: AppTypography.bodyMediumSemiBold,
              onPressed: onToggle,
            ),
          ],
        ],
      ),
    );
  }
}

class HealthMetricHistoryRowTile extends StatelessWidget {
  const HealthMetricHistoryRowTile({super.key, required this.row});

  final HealthMetricHistoryRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                row.dateLabel,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: row.isLatest
                      ? colors.textPrimary
                      : colors.textSecondary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Text(
              row.valueLabel,
              style: AppTypography.bodyMediumSemiBold.copyWith(
                color: row.isLatest ? colors.primary : colors.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        AppProgressBar(
          progress: row.progress,
          height: AppSizes.s4,
          trackColor: colors.borderSubtle,
          glow: row.isLatest,
          animated: true,
        ),
      ],
    );
  }
}
