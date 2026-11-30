import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/workout/models/workout_hero_card.dart';

class DifficultyBolts extends StatelessWidget {
  const DifficultyBolts({
    super.key,
    required this.count,
    this.size = AppSizes.s16,
  });

  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < WorkoutHeroCardItem.maxBolts; i++)
          Icon(
            Icons.bolt_rounded,
            size: size,
            color: i < count ? colors.primary : colors.textFaint,
          ),
      ],
    );
  }
}
