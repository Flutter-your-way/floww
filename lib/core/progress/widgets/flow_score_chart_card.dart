import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';
import 'package:floww/core/progress/widgets/flow_score_calendar.dart';
import 'package:floww/core/progress/widgets/progress_bar_chart.dart';

class FlowScoreChartCard extends StatelessWidget {
  const FlowScoreChartCard({
    super.key,
    required this.title,
    required this.caption,
    required this.report,
    required this.showsCalendar,
    required this.weekdayLabels,
    required this.lowLabel,
    required this.highLabel,
    this.selectedDay,
    this.onSelectDay,
    this.dayDetail,
    this.calendarHint,
  });

  final String title;
  final String caption;
  final FlowScoreReport report;
  final bool showsCalendar;
  final List<String> weekdayLabels;
  final String lowLabel;
  final String highLabel;
  final FlowScoreCalendarDay? selectedDay;
  final ValueChanged<FlowScoreCalendarDay>? onSelectDay;
  final Widget? dayDetail;
  final String? calendarHint;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: title,
            titleStyle: AppTypography.heading4SemiBold,
            trailing: Text(
              caption,
              style: AppTypography.captionMedium.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          if (showsCalendar) ...[
            FlowScoreCalendar(
              weekdayLabels: weekdayLabels,
              days: report.calendar,
              lowLabel: lowLabel,
              highLabel: highLabel,
              selectedDate: selectedDay?.date,
              onSelect: onSelectDay,
            ),
            if (dayDetail != null) ...[
              SizedBox(height: AppSpacing.lg),
              AnimatedSize(
                duration: AppMotion.expand,
                curve: AppMotion.expandCurve,
                child: dayDetail,
              ),
            ],
            if (calendarHint != null) ...[
              SizedBox(height: AppSpacing.md),
              Text(
                calendarHint!,
                textAlign: TextAlign.center,
                style: AppTypography.captionMedium.copyWith(
                  color: context.colors.textFaint,
                ),
              ),
            ],
          ] else
            ProgressBarChart(
              bars: report.bars,
              spacing: report.period == FlowScorePeriod.year
                  ? AppSpacing.xs
                  : AppSpacing.md,
            ),
        ],
      ),
    );
  }
}
