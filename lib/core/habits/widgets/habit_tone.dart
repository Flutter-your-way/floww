import 'package:flutter/material.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/habits/models/habit.dart';

extension HabitTone on HabitIconKind {
  LinearGradient fillOf(BuildContext context) {
    final gradients = context.gradients;
    return switch (this) {
      HabitIconKind.water => gradients.hydrationFill,
      HabitIconKind.coldShower => gradients.carbsFill,
      HabitIconKind.sleep ||
      HabitIconKind.meditation ||
      HabitIconKind.journal ||
      HabitIconKind.book ||
      HabitIconKind.screenFree => gradients.violetFill,
      HabitIconKind.walk ||
      HabitIconKind.dumbbell ||
      HabitIconKind.stretching ||
      HabitIconKind.flame => gradients.progressFill,
      HabitIconKind.noSugar => gradients.sugarFill,
      HabitIconKind.clipboard ||
      HabitIconKind.trophy ||
      HabitIconKind.trend ||
      HabitIconKind.target => gradients.fatsFill,
    };
  }

  Color accentOf(BuildContext context) {
    final colors = fillOf(context).colors;
    return colors[colors.length ~/ 2];
  }
}
