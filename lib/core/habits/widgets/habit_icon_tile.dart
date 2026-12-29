import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/widgets/habit_icon.dart';
import 'package:floww/core/habits/widgets/habit_tone.dart';

class HabitIconTile extends StatelessWidget {
  const HabitIconTile({super.key, required this.icon, this.color, this.emoji});

  final HabitIconKind icon;
  final HabitColorKind? color;
  final String? emoji;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.s48,
      child: Center(
        child: HabitIcon(
          kind: icon,
          emoji: emoji,
          size: AppSizes.s44,
          color: context.colors.primary,
          tone: color?.accentOf(context),
        ),
      ),
    );
  }
}
