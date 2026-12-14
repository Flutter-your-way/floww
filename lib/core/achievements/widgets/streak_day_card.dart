import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/models/streak_day_detail.dart';
import 'package:floww/core/achievements/models/streak_score_line.dart';
import 'package:floww/core/achievements/widgets/streak_day_marker.dart';

class StreakDayCard extends StatelessWidget {
  const StreakDayCard({
    super.key,
    required this.title,
    required this.detail,
    required this.scoreLines,
    required this.recentDays,
    required this.recentLabelOf,
  });

  final String title;
  final StreakDayDetail detail;
  final List<StreakScoreLine> scoreLines;
  final List<StreakDay> recentDays;
  final String Function(StreakDay day) recentLabelOf;

  @override
  Widget build(BuildContext context) {
    final titleStyle = context.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return AppCard(
      variant: AppCardVariant.subtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _DayHeadline(title: title, detail: detail),
          SizedBox(height: AppSpacing.xl),
          for (final line in scoreLines) ...[
            if (line != scoreLines.first) SizedBox(height: AppSpacing.lg),
            _ScoreLineRow(line: line),
          ],
          if (recentDays.isNotEmpty) ...[
            SizedBox(height: AppSpacing.xl3),
            CardHeader(title: 'Recent days', titleStyle: titleStyle),
            for (final day in recentDays) ...[
              SizedBox(height: AppSpacing.lg),
              _RecentDayRow(day: day, label: recentLabelOf(day)),
            ],
          ],
        ],
      ),
    );
  }
}

class _DayHeadline extends StatelessWidget {
  const _DayHeadline({required this.title, required this.detail});

  final String title;
  final StreakDayDetail detail;

  @override
  Widget build(BuildContext context) {
    final subtitle = detail.isRestDay
        ? '${detail.status.label} · Rest day'
        : detail.status.label;

    return Row(
      children: [
        StreakDayMarker(status: detail.status, size: AppSizes.s40),
        SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                subtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreLineRow extends StatelessWidget {
  const _ScoreLineRow({required this.line});

  final StreakScoreLine line;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                line.label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            Text(line.valueLabel, style: context.textTheme.labelMedium),
          ],
        ),
        SizedBox(height: AppSpacing.sm),
        AppProgressBar(progress: line.fraction),
      ],
    );
  }
}

class _RecentDayRow extends StatelessWidget {
  const _RecentDayRow({required this.day, required this.label});

  final StreakDay day;
  final String label;

  @override
  Widget build(BuildContext context) {
    final secondary = context.textTheme.bodySmall?.copyWith(
      color: context.colors.textSecondary,
    );

    return Row(
      children: [
        StreakDayMarker(status: day.status, size: AppSizes.s20),
        SizedBox(width: AppSpacing.lg),
        Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
        Text(day.status.label, style: secondary),
        SizedBox(width: AppSpacing.lg),
        SizedBox(
          width: AppSizes.s28,
          child: Text(
            '${day.score}',
            textAlign: TextAlign.end,
            style: context.textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}
