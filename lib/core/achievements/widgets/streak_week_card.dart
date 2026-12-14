import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/widgets/streak_day_marker.dart';
import 'package:floww/core/achievements/widgets/streak_status_legend.dart';

class StreakWeekCard extends StatelessWidget {
  const StreakWeekCard({super.key, required this.title, required this.days});

  final String title;
  final List<StreakDay> days;

  @override
  Widget build(BuildContext context) {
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
              for (final day in days) Expanded(child: _DayColumn(day: day)),
            ],
          ),
          SizedBox(height: AppSpacing.xl),
          StreakStatusLegend(days: days),
        ],
      ),
    );
  }
}

class _DayColumn extends StatelessWidget {
  const _DayColumn({required this.day});

  final StreakDay day;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          day.label,
          style: context.textTheme.labelMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.md),
        StreakDayMarker(status: day.status),
      ],
    );
  }
}
