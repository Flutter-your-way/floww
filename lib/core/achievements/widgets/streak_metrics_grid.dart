import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/core/achievements/models/streak_metric.dart';
import 'package:floww/core/achievements/widgets/streak_stat_tile.dart';

class StreakMetricsGrid extends StatelessWidget {
  const StreakMetricsGrid({super.key, required this.metrics, this.columns = 3});

  final List<StreakMetric> metrics;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <List<StreakMetric>>[
      for (var start = 0; start < metrics.length; start += columns)
        metrics.sublist(
          start,
          start + columns > metrics.length ? metrics.length : start + columns,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0) SizedBox(height: AppSpacing.lg),
          _MetricRow(metrics: rows[index], columns: columns),
        ],
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.metrics, required this.columns});

  final List<StreakMetric> metrics;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < columns; index++) ...[
            if (index > 0) SizedBox(width: AppSpacing.lg),
            Expanded(
              child: index < metrics.length
                  ? StreakStatTile(
                      label: metrics[index].label,
                      value: metrics[index].value,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }
}
