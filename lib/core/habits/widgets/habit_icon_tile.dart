import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/widgets/habit_icon.dart';

class HabitIconTile extends StatelessWidget {
  const HabitIconTile({super.key, required this.icon});

  final HabitIconKind icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.s48,
      child: Center(
        child: HabitIcon(
          kind: icon,
          size: AppSizes.s44,
          color: context.colors.primary,
        ),
      ),
    );
  }
}
