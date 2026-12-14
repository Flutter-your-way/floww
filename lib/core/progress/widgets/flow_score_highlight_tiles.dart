import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/config/widgets/stats/app_metric_tile.dart';

class FlowScoreHighlightTiles extends StatelessWidget {
  const FlowScoreHighlightTiles({
    super.key,
    required this.report,
    required this.bestLabel,
    required this.worstLabel,
    required this.averageLabel,
    required this.averageCaption,
  });

  final FlowScoreReport report;
  final String bestLabel;
  final String worstLabel;
  final String averageLabel;
  final String averageCaption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final best = report.best;
    final worst = report.worst;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: AppMetricTile(
              label: bestLabel,
              value: '${best?.score ?? 0}',
              caption: best?.label ?? '',
              valueColor: colors.primaryAlt,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppMetricTile(
              label: worstLabel,
              value: '${worst?.score ?? 0}',
              caption: worst?.label ?? '',
              valueColor: colors.accentOrange,
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: AppMetricTile(
              label: averageLabel,
              value: '${report.averageScore}',
              caption: averageCaption,
              valueColor: colors.textQuiet,
            ),
          ),
        ],
      ),
    );
  }
}
