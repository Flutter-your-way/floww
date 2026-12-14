import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/charts/app_line_chart.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/stats/app_metric_tile.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';
import 'package:floww/core/health/view_models/health_metric_detail_view_model.dart';

class HealthMetricTrendCard extends StatelessWidget {
  const HealthMetricTrendCard({super.key, required this.viewModel});

  final HealthMetricDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: viewModel.chartTitle,
            titleStyle: context.textTheme.titleLarge,
          ),
          SizedBox(height: AppSpacing.lg),
          AppGlassSegmentedControl<HealthMetricRange>(
            height: AppSizes.s44,
            items: viewModel.ranges,
            selected: viewModel.range,
            labelOf: viewModel.rangeLabelOf,
            onSelected: viewModel.selectRange,
          ),
          SizedBox(height: AppSpacing.xl2),
          AnimatedSwitcher(
            duration: AppMotion.expand,
            switchInCurve: AppMotion.expandCurve,
            switchOutCurve: AppMotion.collapseCurve,
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [...previous, ?current],
            ),
            child: _HealthMetricTrendPlot(
              key: ValueKey(viewModel.range),
              viewModel: viewModel,
            ),
          ),
          SizedBox(height: AppSpacing.xl2),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AppMetricTile(
                    label: viewModel.averageLabel,
                    value: viewModel.averageValue,
                    caption: viewModel.averageCaption,
                    valueColor: colors.primaryAlt,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppMetricTile(
                    label: viewModel.lowestLabel,
                    value: viewModel.lowestValue,
                    caption: viewModel.lowestCaption,
                    valueColor: colors.textPrimary,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppMetricTile(
                    label: viewModel.highestLabel,
                    value: viewModel.highestValue,
                    caption: viewModel.highestCaption,
                    valueColor: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthMetricTrendPlot extends StatelessWidget {
  const _HealthMetricTrendPlot({super.key, required this.viewModel});

  final HealthMetricDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    if (!viewModel.hasChart) {
      return SizedBox(
        width: double.infinity,
        child: Text(
          viewModel.emptyRangeMessage,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      );
    }

    return AppLineChart(
      samples: viewModel.chartSamples,
      axisLabels: viewModel.axisLabels,
      dateLabels: viewModel.dateLabels,
      minValue: viewModel.axisMin,
      maxValue: viewModel.axisMax,
      showDots: viewModel.showDots,
      pointLabels: viewModel.pointLabels,
      referenceValue: viewModel.referenceValue,
      referenceLabel: viewModel.referenceLabel,
    );
  }
}
