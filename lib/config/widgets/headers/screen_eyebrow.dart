import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/dates/date_change_direction.dart';
import 'package:floww/config/widgets/animations/date_change_transition.dart';

class ScreenEyebrow extends StatelessWidget {
  const ScreenEyebrow({super.key, required this.text, this.direction});

  final String text;
  final DateChangeDirection? direction;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: AppTypography.heading4SemiBold.copyWith(
        color: context.colors.textPrimary,
      ),
    );
    final direction = this.direction;
    if (direction == null) return label;
    return DateChangeTransition(
      value: text,
      direction: direction,
      duration: AppMotion.fast,
      distance: AppMotion.slideDistanceSmall,
      child: label,
    );
  }
}
