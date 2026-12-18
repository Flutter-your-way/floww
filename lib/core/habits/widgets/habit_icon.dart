import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/habits/models/habit.dart';

class HabitIcon extends StatelessWidget {
  const HabitIcon({
    super.key,
    required this.kind,
    required this.size,
    required this.color,
    this.alignment = Alignment.center,
  });

  final HabitIconKind kind;
  final double size;
  final Color color;
  final AlignmentGeometry alignment;

  static IconData iconOf(HabitIconKind kind) => switch (kind) {
    HabitIconKind.clipboard => AppIcons.program,
    HabitIconKind.book => AppIcons.read,
    HabitIconKind.journal => AppIcons.journal,
    HabitIconKind.coldShower => AppIcons.coldShower,
    HabitIconKind.stretching => AppIcons.stretch,
    HabitIconKind.sleep => AppIcons.sleepEarly,
    HabitIconKind.noSugar => AppIcons.sugar,
    HabitIconKind.dumbbell => AppIcons.workouts,
    HabitIconKind.walk => AppIcons.walk,
    HabitIconKind.water => AppIcons.hydrate,
    HabitIconKind.meditation => AppIcons.meditate,
    HabitIconKind.screenFree => AppIcons.screenTime,
    HabitIconKind.flame => AppIcons.streak,
    HabitIconKind.trophy => AppIcons.trophy,
    HabitIconKind.trend => AppIcons.trendUp,
    HabitIconKind.target => AppIcons.target,
  };

  @override
  Widget build(BuildContext context) {
    return AppGlyph(
      iconOf(kind),
      size: size,
      color: color,
      alignment: alignment,
    );
  }
}
