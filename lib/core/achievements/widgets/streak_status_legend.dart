import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/achievements/models/streak_day.dart';
import 'package:floww/core/achievements/models/streak_day_status.dart';
import 'package:floww/core/achievements/widgets/streak_day_marker.dart';

class StreakStatusLegend extends StatelessWidget {
  const StreakStatusLegend({super.key, required this.days});

  static const List<StreakDayStatus> _statuses = [
    StreakDayStatus.completed,
    StreakDayStatus.partial,
    StreakDayStatus.missed,
  ];

  final List<StreakDay> days;

  int _countOf(StreakDayStatus status) =>
      days.where((day) => day.status == status).length;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final status in _statuses) ...[
            if (status != _statuses.first) SizedBox(width: AppSpacing.lg),
            _LegendEntry(status: status, count: _countOf(status)),
          ],
        ],
      ),
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({required this.status, required this.count});

  final StreakDayStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StreakDayMarker(status: status, size: AppSizes.s16),
        SizedBox(width: AppSpacing.xs),
        Text(
          '${status.label} ($count)',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
