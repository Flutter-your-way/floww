import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';

class HabitDot extends StatelessWidget {
  const HabitDot({
    super.key,
    required this.status,
    required this.level,
    this.label,
    this.isToday = false,
    this.isSelected = false,
    this.ringWidth = AppSizes.s2,
  });

  final HabitDayStatus status;
  final HabitHeatmapLevel level;
  final String? label;
  final bool isToday;
  final bool isSelected;
  final double ringWidth;

  static double _alphaOf(HabitHeatmapLevel level) => switch (level) {
    HabitHeatmapLevel.low => AppOpacity.heatmapLow,
    HabitHeatmapLevel.medium => AppOpacity.heatmapMedium,
    HabitHeatmapLevel.high => AppOpacity.heatmapHigh,
    HabitHeatmapLevel.empty || HabitHeatmapLevel.full => 1,
  };

  bool get _isOpen =>
      status == HabitDayStatus.partial && level == HabitHeatmapLevel.empty;

  Color _fillOf(AppColorTokens colors) {
    if (_isOpen) return colors.borderSubtle;
    return switch (status) {
      HabitDayStatus.completed => colors.primary,
      HabitDayStatus.partial => colors.primary.withValues(
        alpha: _alphaOf(level),
      ),
      HabitDayStatus.missed => colors.borderMedium,
      HabitDayStatus.rest => Colors.transparent,
      HabitDayStatus.upcoming => colors.backgroundSurface,
    };
  }

  Color _labelColorOf(AppColorTokens colors) {
    if (_isOpen) return colors.textPrimary;
    return switch (status) {
      HabitDayStatus.completed => colors.backgroundPrimary,
      HabitDayStatus.partial =>
        _alphaOf(level) >= AppOpacity.heatmapHigh
            ? colors.backgroundPrimary
            : colors.textPrimary,
      HabitDayStatus.missed => colors.textSecondary,
      HabitDayStatus.rest => colors.textSubtle,
      HabitDayStatus.upcoming => colors.textFaint,
    };
  }

  Color _ringOf(AppColorTokens colors) {
    if (isSelected) return colors.textPrimary;
    if (isToday) return colors.primaryAlt;
    if (status == HabitDayStatus.rest) return colors.borderMedium;
    return Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = this.label;

    return AnimatedContainer(
      duration: AppMotion.press,
      curve: AppMotion.expandCurve,
      alignment: Alignment.center,
      decoration: AppShapes.decoration(
        color: _fillOf(colors),
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: _ringOf(colors), width: ringWidth),
      ),
      child: label == null
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTypography.captionSemiBold.copyWith(
                  color: _labelColorOf(colors),
                ),
              ),
            ),
    );
  }
}
