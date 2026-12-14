import 'package:flutter/material.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/bright_action_button.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/headers/card_header.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/widgets/meal_time_icon.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class MealBreakdownCard extends StatelessWidget {
  const MealBreakdownCard({
    super.key,
    required this.items,
    required this.onOpenMeal,
    required this.mealsPerDayLabel,
    this.onEditMeals,
    this.onAddToMeal,
    this.onAddMeal,
  });

  final List<MealBreakdownItem> items;
  final String mealsPerDayLabel;
  final VoidCallback? onEditMeals;
  final ValueChanged<MealType> onOpenMeal;
  final ValueChanged<MealType>? onAddToMeal;
  final VoidCallback? onAddMeal;

  @override
  Widget build(BuildContext context) {
    final onAddMeal = this.onAddMeal;
    final onAddToMeal = this.onAddToMeal;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardHeader(
            title: 'Meal Breakdown',
            trailing: _MealsPerDayChip(
              label: mealsPerDayLabel,
              onTap: onEditMeals,
            ),
          ),
          SizedBox(height: AppSpacing.md),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: context.colors.borderSubtle,
              ),
            _MealRow(
              item: items[i],
              onOpen: () => onOpenMeal(items[i].meal),
              onAdd: onAddToMeal == null
                  ? null
                  : () => onAddToMeal(items[i].meal),
            ),
          ],
          if (onAddMeal != null) ...[
            SizedBox(height: AppSpacing.lg),
            BrightActionButton(
              label: 'ADD MEAL',
              icon: AppIcons.plus,
              onPressed: onAddMeal,
            ),
          ],
        ],
      ),
    );
  }
}

class _MealRow extends StatelessWidget {
  const _MealRow({required this.item, required this.onOpen, this.onAdd});

  final MealBreakdownItem item;
  final VoidCallback onOpen;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onAdd = this.onAdd;
    final captionStyle = context.textTheme.bodySmall?.copyWith(
      color: colors.textSecondary,
    );

    return PressScale(
      haptic: true,
      onTap: item.hasItems ? onOpen : onAdd,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            MealTimeIcon(meal: item.meal),
            SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.meal.label, style: context.textTheme.titleMedium),
                  SizedBox(height: AppSpacing.xs),
                  if (item.hasItems) ...[
                    AppProgressBar(
                      progress: item.share,
                      gradient: item.meal.fillOf(context),
                      animated: true,
                    ),
                    SizedBox(height: AppSpacing.xs),
                  ],
                  Text(item.subtitle, style: captionStyle),
                ],
              ),
            ),
            SizedBox(width: AppSpacing.lg),
            if (item.hasItems)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    item.caloriesLabel,
                    style: context.textTheme.labelMedium,
                  ),
                  Text(item.shareLabel, style: captionStyle),
                ],
              )
            else if (onAdd != null)
              CircularHeaderButton(
                icon: AppIcons.plus,
                size: AppSizes.s28,
                iconSize: AppIconSizes.sm,
                iconColor: colors.primary,
                backgroundColor: colors.tint,
                onPressed: onAdd,
              ),
          ],
        ),
      ),
    );
  }
}

class _MealsPerDayChip extends StatelessWidget {
  const _MealsPerDayChip({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: AppShapes.decoration(
          color: colors.tint,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppGlyph(
              AppIcons.filter,
              size: AppIconSizes.sm,
              color: colors.primary,
            ),
            SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
