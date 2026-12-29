import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/widgets/habit_emoji_glyph.dart';

class HabitIcon extends StatelessWidget {
  const HabitIcon({
    super.key,
    required this.kind,
    required this.size,
    required this.color,
    this.tone,
    this.emoji,
    this.glow = true,
    this.alignment = Alignment.center,
  });

  final HabitIconKind kind;
  final double size;
  final Color color;
  final Color? tone;
  final String? emoji;
  final bool glow;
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
    HabitIconKind.running => AppIcons.running,
    HabitIconKind.yoga => AppIcons.yoga,
    HabitIconKind.calisthenics => AppIcons.calisthenics,
    HabitIconKind.heart => AppIcons.heartRate,
    HabitIconKind.breathe => AppIcons.breathe,
    HabitIconKind.mood => AppIcons.mood,
    HabitIconKind.study => AppIcons.study,
    HabitIconKind.wakeEarly => AppIcons.wakeEarly,
    HabitIconKind.sunlight => AppIcons.sunlight,
    HabitIconKind.meal => AppIcons.meal,
    HabitIconKind.veggies => AppIcons.veggies,
    HabitIconKind.fruit => AppIcons.apple,
    HabitIconKind.protein => AppIcons.protein,
    HabitIconKind.coffee => AppIcons.coffee,
    HabitIconKind.supplements => AppIcons.supplements,
    HabitIconKind.alcohol => AppIcons.alcohol,
    HabitIconKind.avoid => AppIcons.avoid,
    HabitIconKind.timer => AppIcons.timer,
    HabitIconKind.music => AppIcons.music,
    HabitIconKind.social => AppIcons.social,
    HabitIconKind.saveMoney => AppIcons.saveMoney,
    HabitIconKind.home => AppIcons.home,
    HabitIconKind.language => AppIcons.language,
    HabitIconKind.camera => AppIcons.camera,
    HabitIconKind.bolt => AppIcons.bolt,
    HabitIconKind.shield => AppIcons.shield,
  };

  @override
  Widget build(BuildContext context) {
    final emoji = this.emoji;
    if (emoji != null) {
      return HabitEmojiGlyph(emoji: emoji, size: size, alignment: alignment);
    }

    return AppGlyph(
      iconOf(kind),
      size: size,
      color: color,
      tone: tone,
      glow: glow,
      alignment: alignment,
    );
  }
}
