import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/progress/app_progress_ring.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class HabitStatusIcon extends StatelessWidget {
  const HabitStatusIcon({
    super.key,
    required this.status,
    required this.progress,
    this.size = AppSizes.s18,
    this.strokeWidth = AppSizes.s2,
  });

  final HabitDayStatus status;
  final double progress;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    switch (status) {
      case HabitDayStatus.completed:
        return AppGlyph(AppIcons.streak, size: size);
      case HabitDayStatus.missed:
        return AppGlyph(AppIcons.close, size: size, color: colors.destructive);
      case HabitDayStatus.rest:
        return AppGlyph(AppIcons.minus, size: size, color: colors.textQuiet);
      case HabitDayStatus.upcoming:
        return AppGlyph(
          AppIcons.unchecked,
          size: size,
          color: colors.borderSubtle,
        );
      case HabitDayStatus.partial:
        return AppProgressRing(
          progress: progress,
          size: size,
          strokeWidth: strokeWidth,
          trackColor: colors.borderSubtle,
          glowColor: colors.primary,
          child: const SizedBox.shrink(),
        );
    }
  }
}
