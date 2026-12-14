import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/period_content_transition.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/headers/flow_period_header.dart';
import 'package:floww/config/widgets/layout/flow_period_swipe_area.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/widgets/habit_dot.dart';
import 'package:floww/core/habits/widgets/habit_dot_calendar.dart';

class HabitDotCalendarCard extends StatelessWidget {
  const HabitDotCalendarCard({
    super.key,
    required this.title,
    required this.periods,
    required this.period,
    required this.periodLabelOf,
    required this.onSelectPeriod,
    required this.rangeTitle,
    required this.rangeCaption,
    required this.movedBack,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.data,
    required this.legend,
  });

  final String title;
  final List<HabitPeriod> periods;
  final HabitPeriod period;
  final String Function(HabitPeriod period) periodLabelOf;
  final ValueChanged<HabitPeriod> onSelectPeriod;
  final String rangeTitle;
  final String rangeCaption;
  final bool movedBack;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final HabitDotCalendarData data;
  final List<HabitLegendItem> legend;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(title: title, titleStyle: AppTypography.heading4SemiBold),
          SizedBox(height: AppSpacing.lg),
          AppGlassSegmentedControl<HabitPeriod>(
            height: AppSizes.s44,
            items: periods,
            selected: period,
            labelOf: periodLabelOf,
            onSelected: onSelectPeriod,
          ),
          SizedBox(height: AppSpacing.lg),
          FlowPeriodSwipeArea(
            canGoPrevious: canGoPrevious,
            canGoNext: canGoNext,
            onPrevious: onPrevious,
            onNext: onNext,
            child: FlowPeriodHeader(
              title: rangeTitle,
              caption: rangeCaption,
              movedBack: movedBack,
              canGoPrevious: canGoPrevious,
              canGoNext: canGoNext,
              onPrevious: onPrevious,
              onNext: onNext,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          FlowPeriodSwipeArea(
            canGoPrevious: canGoPrevious,
            canGoNext: canGoNext,
            onPrevious: onPrevious,
            onNext: onNext,
            child: PeriodContentTransition(
              contentKey: ValueKey((period, rangeTitle)),
              movedBack: movedBack,
              child: HabitDotCalendar(data: data),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          _DotLegend(items: legend),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({required this.items});

  final List<HabitLegendItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: [for (final item in items) _DotLegendChip(item: item)],
    );
  }
}

class _DotLegendChip extends StatelessWidget {
  const _DotLegendChip({required this.item});

  final HabitLegendItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: AppSizes.s12,
          child: HabitDot(
            status: item.status,
            level: item.status == HabitDayStatus.partial
                ? HabitHeatmapLevel.medium
                : HabitHeatmapLevel.full,
            ringWidth: AppSizes.s1,
          ),
        ),
        SizedBox(width: AppSpacing.sm),
        Text(
          item.label,
          style: AppTypography.captionMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}
