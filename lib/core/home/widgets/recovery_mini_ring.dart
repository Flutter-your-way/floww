import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/progress/app_progress_ring.dart';
import 'package:floww/core/home/models/home_view_data.dart';

class RecoveryMiniRing extends StatelessWidget {
  const RecoveryMiniRing({super.key, required this.metric});

  final RecoveryMetric metric;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasData = metric.hasData;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppProgressRing(
          progress: hasData ? metric.percent / 100 : 0,
          size: AppSizes.s24,
          strokeWidth: AppSizes.s2,
          trackColor: colors.backgroundSurface,
          child: Text(
            hasData ? '${metric.percent}' : '–',
            style: AppTypography.captionSemiBoldMicro.copyWith(
              color: hasData ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          metric.label.toUpperCase(),
          maxLines: 1,
          style: AppTypography.captionMediumMicro.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class RecoveryMiniRings extends StatelessWidget {
  const RecoveryMiniRings({super.key, required this.metrics, this.onTap});

  final List<RecoveryMetric> metrics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final metric in metrics) ...[
            if (metric != metrics.first) SizedBox(width: AppSpacing.md),
            RecoveryMiniRing(metric: metric),
          ],
        ],
      ),
    );
  }
}
