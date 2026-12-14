import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/widgets/progress_bar_chart.dart';
import 'package:floww/core/progress/widgets/progress_card_empty_state.dart';
import 'package:floww/core/progress/widgets/flow_score_highlight_tiles.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class FlowScoreSummaryCard extends StatelessWidget {
  const FlowScoreSummaryCard({
    super.key,
    required this.title,
    required this.rangeLabel,
    required this.report,
    required this.periods,
    required this.selectedPeriod,
    required this.periodLabelOf,
    required this.onPeriodSelected,
    required this.scoreLabel,
    required this.deltaLabel,
    required this.isImproving,
    required this.bestLabel,
    required this.worstLabel,
    required this.averageLabel,
    required this.averageCaption,
    required this.reportLinkLabel,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyButtonLabel,
    this.onOpenReport,
    this.onStartWorkout,
  });

  final String title;
  final String rangeLabel;
  final FlowScoreReport report;
  final List<FlowScorePeriod> periods;
  final FlowScorePeriod selectedPeriod;
  final String Function(FlowScorePeriod period) periodLabelOf;
  final ValueChanged<FlowScorePeriod> onPeriodSelected;
  final String scoreLabel;
  final String deltaLabel;
  final bool isImproving;
  final String bestLabel;
  final String worstLabel;
  final String averageLabel;
  final String averageCaption;
  final String reportLinkLabel;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyButtonLabel;
  final VoidCallback? onOpenReport;
  final VoidCallback? onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            titleStyle: AppTypography.heading4SemiBold,
            onTap: onOpenReport,
            showChevron: onOpenReport != null,
            trailing: AnimatedValueText(
              value: rangeLabel,
              alignment: Alignment.centerRight,
              style: AppTypography.bodySmallRegularTight.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          AppGlassSegmentedControl<FlowScorePeriod>(
            height: AppSizes.s44,
            items: periods,
            selected: selectedPeriod,
            labelOf: periodLabelOf,
            onSelected: onPeriodSelected,
          ),
          SizedBox(height: AppSpacing.xl),
          if (!report.hasScores)
            ProgressCardEmptyState(
              icon: AppIcons.bolt,
              title: emptyTitle,
              message: emptyMessage,
              buttonLabel: emptyButtonLabel,
              onPressed: onStartWorkout,
            )
          else ...[
            _FlowScoreHeadline(
              scoreLabel: scoreLabel,
              deltaLabel: deltaLabel,
              isImproving: isImproving,
            ),
            SizedBox(height: AppSpacing.xl),
            FlowScoreHighlightTiles(
              report: report,
              bestLabel: bestLabel,
              worstLabel: worstLabel,
              averageLabel: averageLabel,
              averageCaption: averageCaption,
            ),
            SizedBox(height: AppSpacing.xl),
            ProgressBarChart(
              bars: report.bars,
              spacing: report.period == FlowScorePeriod.year
                  ? AppSpacing.xs
                  : AppSpacing.md,
            ),
          ],
          if (onOpenReport != null) ...[
            SizedBox(height: AppSpacing.lg),
            _FlowScoreReportLink(label: reportLinkLabel, onTap: onOpenReport),
          ],
        ],
      ),
    );
  }
}

class _FlowScoreReportLink extends StatelessWidget {
  const _FlowScoreReportLink({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      haptic: true,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        alignment: Alignment.center,
        decoration: AppShapes.decoration(
          color: colors.backgroundSurface,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGlyph(
              AppIcons.insight,
              size: AppIconSizes.sm,
              color: colors.primaryAlt,
            ),
            SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.bodySmallBoldTight.copyWith(
                color: colors.primaryAlt,
              ),
            ),
            SizedBox(width: AppSpacing.xs),
            AppGlyph(
              AppIcons.arrowRight,
              size: AppIconSizes.sm,
              color: colors.primaryAlt,
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowScoreHeadline extends StatelessWidget {
  const _FlowScoreHeadline({
    required this.scoreLabel,
    required this.deltaLabel,
    required this.isImproving,
  });

  final String scoreLabel;
  final String deltaLabel;
  final bool isImproving;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final deltaColor = isImproving ? colors.primary : colors.accentOrange;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        RollingText(
          text: scoreLabel,
          style: AppTypography.bodyXXXLargeBold.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: AppMotion.expand,
                child: AppGlyph(
                  isImproving ? AppIcons.trendUp : AppIcons.trendDown,
                  key: ValueKey(isImproving),
                  size: AppIconSizes.sm,
                  color: deltaColor,
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              AnimatedSize(
                duration: AppMotion.expand,
                curve: AppMotion.expandCurve,
                alignment: Alignment.centerLeft,
                child: AnimatedValueText(
                  value: deltaLabel,
                  style: AppTypography.bodySmallBoldTight.copyWith(
                    color: deltaColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
