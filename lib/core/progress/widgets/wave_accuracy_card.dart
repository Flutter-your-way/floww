import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/images/wave_avatar_badge.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/progress/models/wave_accuracy.dart';

class WaveAccuracyCard extends StatelessWidget {
  const WaveAccuracyCard({
    super.key,
    required this.title,
    required this.rangeLabel,
    required this.valueLabel,
    required this.caption,
    required this.rows,
  });

  final String title;
  final String rangeLabel;
  final String valueLabel;
  final String caption;
  final List<AccuracyRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            leading: const WaveAvatarBadge(size: AppSizes.s28, contained: true),
            titleStyle: AppTypography.heading4SemiBold,
            trailing: Text(
              rangeLabel,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Text(valueLabel, style: AppTypography.heading2Bold),
          SizedBox(height: AppSpacing.xs),
          Text(
            caption,
            style: AppTypography.bodySmallRegularTight.copyWith(
              color: colors.textSecondary,
            ),
          ),
          for (final row in rows) ...[
            SizedBox(height: AppSpacing.lg),
            _AccuracyStateRow(row: row),
          ],
        ],
      ),
    );
  }
}

class _AccuracyStateRow extends StatelessWidget {
  const _AccuracyStateRow({required this.row});

  final AccuracyRow row;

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
                row.label,
                style: AppTypography.bodySmallRegularTight.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            Text(row.value, style: AppTypography.bodySmallRegularTight),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        AppProgressBar(progress: row.progress, glow: false),
      ],
    );
  }
}
