import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/effects/dashed_border.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';

extension WorkoutDayMarkLabel on WorkoutDayMark {
  String get label => switch (this) {
    WorkoutDayMark.completed => 'Done',
    WorkoutDayMark.missed => 'Missed',
    WorkoutDayMark.rest => 'Rest',
    WorkoutDayMark.planned => 'Planned',
    WorkoutDayMark.beforePlan => 'Before plan',
  };
}

class WorkoutDayMarker extends StatelessWidget {
  const WorkoutDayMarker({
    super.key,
    required this.mark,
    this.label,
    this.isToday = false,
    this.isInStreak = false,
    this.isSelected = false,
    this.size = AppSizes.s32,
  });

  final WorkoutDayMark mark;
  final String? label;
  final bool isToday;
  final bool isInStreak;
  final bool isSelected;
  final double size;

  static const double _todayRingGap = AppSizes.s4;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = this.label;
    final isDone = mark == WorkoutDayMark.completed;
    final (fill, foreground) = switch (mark) {
      WorkoutDayMark.completed => (colors.primary, colors.backgroundPrimary),
      WorkoutDayMark.missed => (
        isSelected ? colors.destructive : Colors.transparent,
        isSelected ? colors.textPrimary : colors.destructiveBorder,
      ),
      WorkoutDayMark.planned => (colors.tint, colors.primaryAlt),
      WorkoutDayMark.rest || WorkoutDayMark.beforePlan => (
        Colors.transparent,
        isInStreak || isToday ? colors.textPrimary : colors.textMuted,
      ),
    };

    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
        border: mark == WorkoutDayMark.missed
            ? Border.all(
                color: isSelected
                    ? colors.destructiveBorder
                    : colors.destructiveOutline,
              )
            : null,
      ),
      child: label == null
          ? null
          : Text(
              label,
              style: AppTypography.labelSmallSemiBold.copyWith(
                color: foreground,
                fontWeight: isDone ? FontWeight.w700 : null,
              ),
            ),
    );

    final marker = switch (mark) {
      WorkoutDayMark.beforePlan => Opacity(
        opacity: AppOpacity.disabled,
        child: circle,
      ),
      WorkoutDayMark.planned when !isToday => DashedBorder(
        color: colors.borderAccent,
        radius: size / 2,
        dashLength: AppSizes.s4,
        gapLength: AppSizes.s3,
        child: circle,
      ),
      _ => circle,
    };
    if (!isToday) return marker;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        marker,
        Positioned.fill(
          left: -_todayRingGap,
          top: -_todayRingGap,
          right: -_todayRingGap,
          bottom: -_todayRingGap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colors.textPrimary, width: AppSizes.s2),
            ),
          ),
        ),
      ],
    );
  }
}
