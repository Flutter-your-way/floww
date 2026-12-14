import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_glass.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/animations/tab_reveal_scope.dart';
import 'package:floww/core/progress/models/flow_score_report.dart';

class FlowScoreCalendar extends StatelessWidget {
  const FlowScoreCalendar({
    super.key,
    required this.weekdayLabels,
    required this.days,
    required this.lowLabel,
    required this.highLabel,
    this.selectedDate,
    this.onSelect,
  });

  static const int _lowScore = 40;
  static const int _mediumScore = 60;
  static const int _highScore = 80;
  static const Duration _revealDuration = Duration(milliseconds: 900);
  static const double _revealStagger = 0.018;
  static const double _revealSpan = 0.42;
  static const double _revealScale = 0.82;

  final List<String> weekdayLabels;
  final List<FlowScoreCalendarDay?> days;
  final String lowLabel;
  final String highLabel;
  final DateTime? selectedDate;
  final ValueChanged<FlowScoreCalendarDay>? onSelect;

  static double intensityOf(int score) {
    if (score < _lowScore) return AppOpacity.heatmapLow;
    if (score < _mediumScore) return AppOpacity.heatmapMedium;
    if (score < _highScore) return AppOpacity.heatmapHigh;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = (days.length / DateTime.daysPerWeek).ceil();
    final firstDay = days.whereType<FlowScoreCalendarDay>().firstOrNull;
    final selected = selectedDate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var index = 0; index < weekdayLabels.length; index++) ...[
              if (index > 0) SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  weekdayLabels[index],
                  textAlign: TextAlign.center,
                  style: AppTypography.captionSemiBold.copyWith(
                    color: index >= DateTime.daysPerWeek - 2
                        ? colors.textFaint
                        : colors.textSubtle,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.md),
        TweenAnimationBuilder<double>(
          key: ValueKey((TabRevealScope.epochOf(context), firstDay?.date)),
          tween: Tween<double>(begin: 0, end: 1),
          duration: _revealDuration,
          builder: (context, t, child) => Column(
            children: [
              for (var row = 0; row < rows; row++) ...[
                if (row > 0) SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    for (
                      var column = 0;
                      column < DateTime.daysPerWeek;
                      column++
                    ) ...[
                      if (column > 0) SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _FlowCalendarCell(
                          day: _dayAt(row * DateTime.daysPerWeek + column),
                          reveal: _revealOf(
                            t,
                            row * DateTime.daysPerWeek + column,
                          ),
                          isSelected: _isSelected(
                            _dayAt(row * DateTime.daysPerWeek + column),
                            selected,
                          ),
                          onSelect: onSelect,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        _FlowCalendarLegend(lowLabel: lowLabel, highLabel: highLabel),
      ],
    );
  }

  FlowScoreCalendarDay? _dayAt(int index) =>
      index < days.length ? days[index] : null;

  bool _isSelected(FlowScoreCalendarDay? day, DateTime? selected) =>
      day != null &&
      selected != null &&
      day.date.year == selected.year &&
      day.date.month == selected.month &&
      day.date.day == selected.day;

  double _revealOf(double t, int index) {
    final start = (index * _revealStagger).clamp(0.0, 1 - _revealSpan);
    return AppMotion.expandCurve.transform(
      Interval(start, start + _revealSpan).transform(t),
    );
  }

  static double revealScaleOf(double reveal) =>
      _revealScale + (1 - _revealScale) * reveal;
}

class _FlowCalendarCell extends StatelessWidget {
  const _FlowCalendarCell({
    required this.day,
    required this.reveal,
    required this.isSelected,
    this.onSelect,
  });

  final FlowScoreCalendarDay? day;
  final double reveal;
  final bool isSelected;
  final ValueChanged<FlowScoreCalendarDay>? onSelect;

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    if (day == null) return const AspectRatio(aspectRatio: 1);

    final onSelect = this.onSelect;
    final cell = day.isActive
        ? _ActiveDay(day: day, isSelected: isSelected)
        : _QuietDay(day: day);

    return Opacity(
      opacity: reveal,
      child: Transform.scale(
        scale: FlowScoreCalendar.revealScaleOf(reveal),
        child: AspectRatio(
          aspectRatio: 1,
          child: day.isActive && onSelect != null
              ? PressScale(
                  haptic: true,
                  onTap: () => onSelect(day),
                  child: cell,
                )
              : cell,
        ),
      ),
    );
  }
}

class _ActiveDay extends StatelessWidget {
  const _ActiveDay({required this.day, required this.isSelected});

  final FlowScoreCalendarDay day;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final intensity = FlowScoreCalendar.intensityOf(day.score);
    final isBright = intensity >= AppOpacity.heatmapHigh;
    final textColor = isBright ? colors.backgroundPrimary : colors.textPrimary;
    final ringColor = isSelected
        ? colors.textPrimary
        : day.isToday
        ? colors.primaryAlt
        : Colors.transparent;

    return AnimatedContainer(
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: AppShapes.decoration(
        color: colors.primary.withValues(alpha: intensity),
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: ringColor, width: AppSizes.s2),
        shadows: [
          if (isSelected || day.isToday)
            BoxShadow(
              color: colors.primary.withValues(
                alpha: AppGlass.indicatorGlowOpacity,
              ),
              blurRadius: AppGlass.indicatorGlowBlur,
            ),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              day.dayLabel,
              style: AppTypography.captionMediumMicro.copyWith(
                color: textColor.withValues(alpha: AppOpacity.mutedIcon),
              ),
            ),
            Text(
              '${day.score}',
              style: AppTypography.bodySmallBoldTight.copyWith(
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuietDay extends StatelessWidget {
  const _QuietDay({required this.day});

  final FlowScoreCalendarDay day;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      alignment: Alignment.center,
      decoration: AppShapes.decoration(
        color: day.isFuture ? Colors.transparent : colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: day.isToday ? colors.primaryAlt : Colors.transparent,
          width: AppSizes.s2,
        ),
      ),
      child: Text(
        day.dayLabel,
        style: AppTypography.captionMedium.copyWith(
          color: day.isFuture ? colors.textFaint : colors.textSubtle,
        ),
      ),
    );
  }
}

class _FlowCalendarLegend extends StatelessWidget {
  const _FlowCalendarLegend({required this.lowLabel, required this.highLabel});

  static const List<double> _steps = [
    AppOpacity.heatmapLow,
    AppOpacity.heatmapMedium,
    AppOpacity.heatmapHigh,
    1,
  ];

  final String lowLabel;
  final String highLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppTypography.captionMedium.copyWith(
      color: colors.textSubtle,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(lowLabel, style: style),
        SizedBox(width: AppSpacing.sm),
        for (var index = 0; index < _steps.length; index++) ...[
          if (index > 0) SizedBox(width: AppSpacing.xs),
          Container(
            width: AppSizes.s12,
            height: AppSizes.s12,
            decoration: AppShapes.decoration(
              color: colors.primary.withValues(alpha: _steps[index]),
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
          ),
        ],
        SizedBox(width: AppSpacing.sm),
        Text(highLabel, style: style),
      ],
    );
  }
}
