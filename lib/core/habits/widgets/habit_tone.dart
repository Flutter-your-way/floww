import 'package:flutter/material.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/habits/models/habit.dart';

extension HabitColorTone on HabitColorKind {
  LinearGradient fillOf(BuildContext context) {
    final gradients = context.gradients;
    return switch (this) {
      HabitColorKind.lime => gradients.limeFill,
      HabitColorKind.green => gradients.fiberFill,
      HabitColorKind.teal => gradients.tealFill,
      HabitColorKind.sky => gradients.hydrationFill,
      HabitColorKind.blue => gradients.blueFill,
      HabitColorKind.violet => gradients.violetFill,
      HabitColorKind.magenta => gradients.magentaFill,
      HabitColorKind.pink => gradients.proteinFill,
      HabitColorKind.red => gradients.destructiveFill,
      HabitColorKind.orange => gradients.caloriesFill,
      HabitColorKind.yellow => gradients.fatsFill,
    };
  }

  Color accentOf(BuildContext context) => _middleOf(fillOf(context));
}

extension HabitTone on HabitIconKind {
  LinearGradient fillOf(BuildContext context, {HabitColorKind? color}) {
    if (color != null) return color.fillOf(context);
    final gradients = context.gradients;
    return switch (this) {
      HabitIconKind.water ||
      HabitIconKind.clipboard ||
      HabitIconKind.camera => gradients.hydrationFill,
      HabitIconKind.coldShower => gradients.carbsFill,
      HabitIconKind.language => gradients.blueFill,
      HabitIconKind.breathe || HabitIconKind.shield => gradients.tealFill,
      HabitIconKind.sleep ||
      HabitIconKind.meditation ||
      HabitIconKind.journal ||
      HabitIconKind.book ||
      HabitIconKind.study ||
      HabitIconKind.yoga ||
      HabitIconKind.alcohol ||
      HabitIconKind.screenFree => gradients.violetFill,
      HabitIconKind.walk ||
      HabitIconKind.dumbbell ||
      HabitIconKind.stretching ||
      HabitIconKind.flame => gradients.progressFill,
      HabitIconKind.calisthenics ||
      HabitIconKind.social ||
      HabitIconKind.home ||
      HabitIconKind.bolt => gradients.limeFill,
      HabitIconKind.heart ||
      HabitIconKind.protein ||
      HabitIconKind.supplements ||
      HabitIconKind.music => gradients.proteinFill,
      HabitIconKind.fruit || HabitIconKind.avoid => gradients.destructiveFill,
      HabitIconKind.running ||
      HabitIconKind.meal ||
      HabitIconKind.veggies => gradients.caloriesFill,
      HabitIconKind.noSugar || HabitIconKind.coffee => gradients.sugarFill,
      HabitIconKind.mood ||
      HabitIconKind.wakeEarly ||
      HabitIconKind.sunlight ||
      HabitIconKind.timer ||
      HabitIconKind.saveMoney ||
      HabitIconKind.trophy ||
      HabitIconKind.trend ||
      HabitIconKind.target => gradients.fatsFill,
    };
  }

  Color accentOf(BuildContext context, {HabitColorKind? color}) =>
      _middleOf(fillOf(context, color: color));
}

Color _middleOf(LinearGradient fill) => fill.colors[fill.colors.length ~/ 2];
