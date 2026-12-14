import 'package:flutter/material.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/widgets/meal_time_icon.dart';

class MealTimelineCard extends StatelessWidget {
  const MealTimelineCard({
    super.key,
    required this.entries,
    required this.onSelect,
  });

  final List<MealTimelineEntry> entries;
  final ValueChanged<MealType> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CardHeader(title: 'Meal Timeline', showChevron: true),
          SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              for (final entry in entries)
                Expanded(
                  child: PressScale(
                    haptic: true,
                    onTap: () => onSelect(entry.meal),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MealTimeIcon(
                              meal: entry.meal,
                              size: AppIconSizes.lg,
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                entry.meal.shortLabel,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              entry.caloriesLabel,
                              style: context.textTheme.titleLarge?.copyWith(
                                color: entry.isSelected
                                    ? colors.primary
                                    : colors.textPrimary,
                              ),
                            ),
                            SizedBox(width: AppSpacing.xxs),
                            Text(
                              'kcal',
                              style: context.textTheme.labelSmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
