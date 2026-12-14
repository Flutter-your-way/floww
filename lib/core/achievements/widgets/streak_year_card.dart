import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/achievements/models/streak_month_stat.dart';
import 'package:floww/core/progress/models/progress_view_data.dart';
import 'package:floww/core/progress/widgets/progress_bar_chart.dart';

class StreakYearCard extends StatelessWidget {
  const StreakYearCard({
    super.key,
    required this.bars,
    required this.months,
    required this.monthLabelOf,
    required this.percentLabelOf,
    required this.daysLabelOf,
  });

  static const int _columns = 3;

  final List<ProgressBarPoint> bars;
  final List<StreakMonthStat> months;
  final String Function(StreakMonthStat month) monthLabelOf;
  final String Function(StreakMonthStat month) percentLabelOf;
  final String Function(StreakMonthStat month) daysLabelOf;

  @override
  Widget build(BuildContext context) {
    final titleStyle = context.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final rows = <List<StreakMonthStat>>[
      for (var start = 0; start < months.length; start += _columns)
        months.sublist(start, start + _columns),
    ];

    return AppCard(
      variant: AppCardVariant.subtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CardHeader(title: 'Monthly consistency', titleStyle: titleStyle),
          SizedBox(height: AppSpacing.xl),
          ProgressBarChart(
            bars: bars,
            trackHeight: AppSizes.s96,
            spacing: AppSpacing.xs,
          ),
          SizedBox(height: AppSpacing.xl3),
          CardHeader(title: 'Monthly breakdown', titleStyle: titleStyle),
          for (final row in rows) ...[
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                for (final month in row)
                  Expanded(
                    child: _MonthEntry(
                      month: monthLabelOf(month),
                      percent: percentLabelOf(month),
                      days: daysLabelOf(month),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MonthEntry extends StatelessWidget {
  const _MonthEntry({
    required this.month,
    required this.percent,
    required this.days,
  });

  final String month;
  final String percent;
  final String days;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          month,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(percent, style: AppTypography.bodyLargeSemiBold),
        Text(
          days,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.captionMediumSmall.copyWith(
            color: context.colors.textFaint,
          ),
        ),
      ],
    );
  }
}
