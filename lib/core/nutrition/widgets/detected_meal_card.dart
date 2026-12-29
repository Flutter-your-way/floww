import 'package:floww/config/widgets/animations/app_card_pop.dart';
import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/animations/animated_value_text.dart';
import 'package:floww/config/widgets/animations/rolling_text.dart';
import 'package:floww/core/nutrition/models/food_ingredient_item.dart';
import 'package:floww/core/nutrition/models/micronutrient_progress.dart';
import 'package:floww/core/nutrition/widgets/micronutrient_progress_list.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DetectedMealCard extends StatelessWidget {
  const DetectedMealCard({
    super.key,
    required this.label,
    required this.photo,
    required this.mealName,
    required this.servingLabel,
    required this.calories,
    required this.dailyGoal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.micronutrients,
    this.description,
    this.ingredients = const [],
  });

  final String label;
  final Widget photo;
  final String mealName;
  final String servingLabel;
  final String calories;
  final String dailyGoal;
  final String protein;
  final String carbs;
  final String fat;
  final List<MicronutrientProgress> micronutrients;
  final String? description;
  final List<FoodIngredientItem> ingredients;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final description = this.description;

    return AppCardPop(
      child: Container(
        padding: const EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.xl,
          bottom: AppSpacing.md,
        ),
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: colors.borderAccent),
          shadows: [BoxShadow(color: colors.tint, blurRadius: AppSizes.s16)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                photo,
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(mealName, style: context.textTheme.titleMedium),
                      SizedBox(height: AppSpacing.xxs),
                      _ServingLabel(label: servingLabel),
                    ],
                  ),
                ),
              ],
            ),
            if (description != null) ...[
              SizedBox(height: AppSpacing.lg),
              Text(
                description,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            _CaloriesSummary(calories: calories, dailyGoal: dailyGoal),
            SizedBox(height: AppSpacing.xl3),
            const SectionLabel(label: 'Macronutrients'),
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _MacroTile(
                    label: 'Protein',
                    value: protein,
                    color: colors.proteinAccent,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _MacroTile(
                    label: 'Carbs',
                    value: carbs,
                    color: colors.carbsAccent,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _MacroTile(
                    label: 'Fat',
                    value: fat,
                    color: colors.fatAccent,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xl3),
            if (ingredients.isNotEmpty) ...[
              const SectionLabel(label: "What's in it"),
              SizedBox(height: AppSpacing.md),
              for (final item in ingredients) _IngredientRow(item: item),
              SizedBox(height: AppSpacing.xl3),
            ],
            const SectionLabel(label: 'Micronutrients'),
            MicronutrientProgressList(items: micronutrients),
          ],
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.item});

  final FoodIngredientItem item;

  @override
  Widget build(BuildContext context) {
    final captionStyle = context.textTheme.labelSmall?.copyWith(
      color: context.colors.textSecondary,
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: context.textTheme.bodySmall),
                Text(item.quantity, style: captionStyle),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Text(item.calories, style: captionStyle),
        ],
      ),
    );
  }
}

class _CaloriesSummary extends StatelessWidget {
  const _CaloriesSummary({required this.calories, required this.dailyGoal});

  final String calories;
  final String dailyGoal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final captionStyle = context.textTheme.labelSmall?.copyWith(
      color: colors.textMuted,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Calories', style: context.textTheme.bodyMedium),
              SizedBox(height: AppSpacing.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  RollingText(
                    text: calories,
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  Text('kcal', style: captionStyle),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Daily Goal', style: captionStyle),
            SizedBox(height: AppSpacing.xs),
            RollingText(
              text: dailyGoal,
              style: context.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MacroTile extends StatelessWidget {
  const _MacroTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: context.colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          RollingText(
            text: value,
            style: context.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServingLabel extends StatelessWidget {
  const _ServingLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        AppGlyph(
          AppIcons.bodyComposition,
          size: AppIconSizes.sm,
          color: colors.textSecondary,
        ),
        SizedBox(width: AppSpacing.xs),
        Flexible(
          child: AnimatedValueText(
            value: label,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
