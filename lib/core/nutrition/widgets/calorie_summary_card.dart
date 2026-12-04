import 'package:flutter/material.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/nutrition/widgets/goal_ring_summary.dart';

class CalorieSummaryCard extends StatelessWidget {
  const CalorieSummaryCard({
    super.key,
    required this.goalValue,
    required this.remainingValue,
    required this.consumedValue,
    required this.shareLabel,
    required this.progress,
    this.onQuickLog,
  });

  final String goalValue;
  final String remainingValue;
  final String consumedValue;
  final String shareLabel;
  final double progress;
  final VoidCallback? onQuickLog;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      haptic: true,
      onTap: onQuickLog,
      child: AppCard(
        variant: AppCardVariant.glow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              title: 'Calorie Summary',
              icon: Icons.bolt_rounded,
              trailing: onQuickLog == null
                  ? null
                  : Icon(
                      Icons.add_circle_outline_rounded,
                      size: AppSizes.s20,
                      color: context.colors.primary,
                    ),
            ),
            SizedBox(height: AppSpacing.xl),
            GoalRingSummary(
              goalValue: goalValue,
              remainingValue: remainingValue,
              shareLabel: shareLabel,
              progress: progress,
              consumedValue: consumedValue,
              consumedUnit: 'kcal',
              gradient: context.gradients.caloriesFill,
            ),
          ],
        ),
      ),
    );
  }
}
