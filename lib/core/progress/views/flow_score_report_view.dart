import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_empty_state_card.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/view_models/flow_score_report_view_model.dart';
import 'package:floww/core/progress/widgets/flow_day_detail.dart';
import 'package:floww/config/widgets/headers/flow_period_header.dart';
import 'package:floww/config/widgets/layout/flow_period_swipe_area.dart';
import 'package:floww/core/progress/widgets/flow_score_chart_card.dart';
import 'package:floww/core/progress/widgets/flow_score_entry_row.dart';
import 'package:floww/core/progress/widgets/flow_score_highlight_tiles.dart';
import 'package:floww/core/progress/widgets/flow_score_pillars_card.dart';
import 'package:floww/core/progress/widgets/flow_score_report_hero.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class FlowScoreReportView extends StatelessWidget {
  const FlowScoreReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<FlowScoreReportViewModel>();

    return InnerPageScaffold(
      title: viewModel.title,
      onBack: () => NavigationService.instance.pop(),
      topSpacing: AppSpacing.xs,
      children: [
        FlowPeriodSwipeArea(
          canGoPrevious: viewModel.canGoPrevious,
          canGoNext: viewModel.canGoNext,
          onPrevious: viewModel.goPrevious,
          onNext: viewModel.goNext,
          peek: viewModel.showSwipeHint,
          child: FlowPeriodHeader(
            title: viewModel.rangeTitle,
            caption: viewModel.rangeCaption,
            movedBack: viewModel.movedBack,
            canGoPrevious: viewModel.canGoPrevious,
            canGoNext: viewModel.canGoNext,
            onPrevious: viewModel.goPrevious,
            onNext: viewModel.goNext,
            hint: viewModel.showSwipeHint ? viewModel.swipeHintLabel : null,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        AppGlassSegmentedControl<FlowScorePeriod>(
          items: viewModel.periods,
          selected: viewModel.period,
          labelOf: viewModel.periodLabel,
          onSelected: viewModel.selectPeriod,
        ),
        SizedBox(height: AppSpacing.xl),
        AnimatedSwitcher(
          duration: AppMotion.expand,
          switchInCurve: AppMotion.expandCurve,
          switchOutCurve: AppMotion.collapseCurve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: _FlowScoreReportBody(
            key: ValueKey(viewModel.period),
            viewModel: viewModel,
          ),
        ),
      ],
    );
  }
}

class _FlowScoreReportBody extends StatelessWidget {
  const _FlowScoreReportBody({super.key, required this.viewModel});

  final FlowScoreReportViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final report = viewModel.report;
    final selectedDay = viewModel.selectedDay;

    if (viewModel.isLoading) return const AppSectionLoader();
    if (!report.hasScores) {
      return AppEmptyStateCard(
        title: viewModel.emptyTitle,
        message: viewModel.emptyMessage,
        icon: AppIcons.bolt,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlowScoreReportHero(
          title: viewModel.averageTitle,
          score: report.averageScore,
          deltaLabel: viewModel.deltaLabel,
          hasDelta: viewModel.hasDelta,
          isImproving: viewModel.isImproving,
          previousLabel: viewModel.previousLabel,
          consistencyLabel: viewModel.consistencyLabel,
          consistencyValue: viewModel.consistencyValue,
          consistencyPercent: viewModel.consistencyPercent,
          consistency: viewModel.consistency,
        ),
        SizedBox(height: AppSpacing.lg),
        FlowScoreHighlightTiles(
          report: report,
          bestLabel: viewModel.bestLabel,
          worstLabel: viewModel.worstLabel,
          averageLabel: viewModel.averageLabel,
          averageCaption: viewModel.averageCaption,
        ),
        SizedBox(height: AppSpacing.lg),
        FlowScoreChartCard(
          title: viewModel.chartTitle,
          caption: viewModel.chartCaption,
          report: report,
          showsCalendar: viewModel.showsCalendar,
          weekdayLabels: FlowScoreReportViewModel.calendarWeekdays,
          lowLabel: viewModel.legendLowLabel,
          highLabel: viewModel.legendHighLabel,
          selectedDay: selectedDay,
          onSelectDay: viewModel.selectDay,
          calendarHint: viewModel.calendarHint,
          dayDetail: selectedDay == null
              ? null
              : FlowDayDetail(
                  title: viewModel.dayTitleOf(selectedDay),
                  scoreLabel: viewModel.dayScoreLabel,
                  score: selectedDay.score,
                  pillars: viewModel.dayPillarsOf(selectedDay),
                ),
        ),
        SizedBox(height: AppSpacing.lg),
        FlowScorePillarsCard(
          title: viewModel.pillarsTitle,
          caption: viewModel.pillarsCaption,
          pillars: viewModel.pillars,
          insight: viewModel.pillarsInsight,
        ),
        SizedBox(height: AppSpacing.xl3),
        Text(
          viewModel.entriesTitle,
          style: AppTypography.heading4SemiBold.copyWith(
            color: context.colors.textPrimary,
          ),
        ),
        for (final entry in report.entries) ...[
          SizedBox(height: AppSpacing.md),
          FlowScoreEntryRow(entry: entry, inactiveLabel: viewModel.restLabel),
        ],
      ],
    );
  }
}
