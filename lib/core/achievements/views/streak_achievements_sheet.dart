import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/widgets/headers/flow_period_header.dart';
import 'package:floww/config/widgets/layout/flow_period_swipe_area.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/achievements/models/streak_period.dart';
import 'package:floww/core/achievements/models/streak_summary.dart';
import 'package:floww/core/achievements/view_models/streak_history_view_model.dart';
import 'package:floww/core/achievements/widgets/streak_day_card.dart';
import 'package:floww/core/achievements/widgets/streak_metrics_grid.dart';
import 'package:floww/core/achievements/widgets/streak_milestones_card.dart';
import 'package:floww/core/achievements/widgets/streak_month_card.dart';
import 'package:floww/core/achievements/widgets/streak_stat_tile.dart';
import 'package:floww/config/widgets/animations/period_content_transition.dart';
import 'package:floww/core/achievements/widgets/streak_week_card.dart';
import 'package:floww/core/achievements/widgets/streak_year_card.dart';
import 'package:floww/core/progress/services/progress_service.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class StreakAchievementsSheet extends StatelessWidget {
  const StreakAchievementsSheet({
    super.key,
    required this.summary,
    this.progressService,
  });

  static const double _maxHeightFactor = 0.9;

  final StreakSummary summary;
  final ProgressService? progressService;

  static Future<void> show(
    BuildContext context, {
    required StreakSummary summary,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => StreakAchievementsSheet(summary: summary),
    );
  }

  void _openAchievements() {
    NavigationService.instance.pop();
    NavigationService.instance.push(AppRouter.achievements);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          StreakHistoryViewModel(summary, progressService: progressService),
      child: AppFloatingSheet(
        animateResize: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * _maxHeightFactor,
          ),
          child: AppSheetPanel(
            title: 'Streak & Achievements',
            onClose: () => NavigationService.instance.pop(),
            clampScroll: true,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _StreakHistorySection(summary: summary),
                SizedBox(height: AppSpacing.xl),
                StreakMilestonesCard(
                  milestones: summary.milestones,
                  onSeeAll: _openAchievements,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakStatsRow extends StatelessWidget {
  const _StreakStatsRow({required this.summary});

  final StreakSummary summary;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: StreakStatTile(
              label: 'Current',
              value: summary.currentLabel,
            ),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: StreakStatTile(label: 'Best', value: summary.bestLabel),
          ),
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: StreakStatTile(label: 'Month', value: summary.monthLabel),
          ),
        ],
      ),
    );
  }
}

class _StreakHistorySection extends StatelessWidget {
  const _StreakHistorySection({required this.summary});

  final StreakSummary summary;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StreakHistoryViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassSegmentedControl<StreakPeriod>(
          height: AppSizes.s44,
          items: viewModel.periods,
          selected: viewModel.period,
          labelOf: (period) => period.label,
          onSelected: viewModel.selectPeriod,
          bouncy: false,
        ),
        SizedBox(height: AppSpacing.lg),
        FlowPeriodSwipeArea(
          canGoPrevious: viewModel.canGoBack,
          canGoNext: viewModel.canGoForward,
          onPrevious: viewModel.previous,
          onNext: viewModel.next,
          child: FlowPeriodHeader(
            title: viewModel.rangeTitle,
            caption: viewModel.rangeCaption,
            movedBack: viewModel.movedBack,
            canGoPrevious: viewModel.canGoBack,
            canGoNext: viewModel.canGoForward,
            onPrevious: viewModel.previous,
            onNext: viewModel.next,
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        _StreakStatsRow(summary: summary),
        SizedBox(height: AppSpacing.lg),
        FlowPeriodSwipeArea(
          canGoPrevious: viewModel.canGoBack,
          canGoNext: viewModel.canGoForward,
          onPrevious: viewModel.previous,
          onNext: viewModel.next,
          child: PeriodContentTransition(
            contentKey: ValueKey((viewModel.period, viewModel.rangeTitle)),
            movedBack: viewModel.movedBack,
            slide: false,
            child: _PeriodContent(viewModel: viewModel),
          ),
        ),
      ],
    );
  }
}

class _PeriodContent extends StatelessWidget {
  const _PeriodContent({required this.viewModel});

  final StreakHistoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final metrics = StreakMetricsGrid(metrics: viewModel.metrics);
    final gap = SizedBox(height: AppSpacing.lg);

    final children = switch (viewModel.period) {
      StreakPeriod.day => [
        metrics,
        gap,
        StreakDayCard(
          title: viewModel.dayTitle,
          detail: viewModel.dayDetail,
          scoreLines: viewModel.dayScoreLines,
          recentDays: viewModel.recentDays,
          recentLabelOf: viewModel.recentDayLabel,
        ),
      ],
      StreakPeriod.week => [
        StreakWeekCard(title: 'Daily activity', days: viewModel.weekDays),
        gap,
        metrics,
      ],
      StreakPeriod.month => [
        StreakMonthCard(
          title: viewModel.monthTitle,
          days: viewModel.monthDays,
          leadingBlanks: viewModel.monthLeadingBlanks,
          weekdayLabels: viewModel.weekdayInitials,
        ),
        gap,
        metrics,
      ],
      StreakPeriod.year => [
        metrics,
        gap,
        StreakYearCard(
          bars: viewModel.yearBars,
          months: viewModel.yearMonths,
          monthLabelOf: viewModel.monthShortLabel,
          percentLabelOf: viewModel.monthPercentLabel,
          daysLabelOf: viewModel.monthDaysLabel,
        ),
      ],
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
