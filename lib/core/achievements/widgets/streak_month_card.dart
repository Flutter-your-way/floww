import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/widgets/streak_day_marker.dart';
import 'package:floww/core/achievements/widgets/streak_status_legend.dart';

class StreakMonthCard extends StatelessWidget {
  const StreakMonthCard({
    super.key,
    required this.title,
    required this.days,
    required this.leadingBlanks,
    required this.weekdayLabels,
  });

  final String title;
  final List<StreakDay> days;
  final int leadingBlanks;
  final List<String> weekdayLabels;

  @override
  Widget build(BuildContext context) {
    final columns = weekdayLabels.length;
    final cells = <StreakDay?>[
      for (var index = 0; index < leadingBlanks; index++) null,
      ...days,
    ];
    while (cells.length % columns != 0) {
      cells.add(null);
    }
    final weeks = <List<StreakDay?>>[
      for (var start = 0; start < cells.length; start += columns)
        cells.sublist(start, start + columns),
    ];

    return AppCard(
      variant: AppCardVariant.subtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          CardHeader(
            title: title,
            titleStyle: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              for (final label in weekdayLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
          for (final week in weeks) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (final day in week)
                  Expanded(
                    child: day == null
                        ? const SizedBox.shrink()
                        : _CalendarCell(day: day),
                  ),
              ],
            ),
          ],
          SizedBox(height: AppSpacing.xl),
          StreakStatusLegend(days: days),
        ],
      ),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({required this.day});

  final StreakDay day;

  @override
  Widget build(BuildContext context) {
    final date = day.date;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreakDayMarker(status: day.status, size: AppSizes.s24),
        SizedBox(height: AppSpacing.xxs),
        Text(
          date == null ? '' : '${date.day}',
          style: AppTypography.captionMediumSmall.copyWith(
            color: context.colors.textFaint,
          ),
        ),
      ],
    );
  }
}
