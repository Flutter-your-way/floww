import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/nutrition/models/food_ingredient_item.dart';
import 'package:floww/core/nutrition/models/micronutrient_progress.dart';
import 'package:floww/core/nutrition/widgets/detected_meal_card.dart';
import 'package:floww/core/nutrition/widgets/food_sheet_actions.dart';
import 'package:floww/config/constants/app_icons.dart';

class FoodScanReviewPanel extends StatelessWidget {
  const FoodScanReviewPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.photo,
    required this.mealName,
    required this.servingLabel,
    required this.portionHint,
    this.portionPicker,
    required this.cardLabel,
    required this.confirmLabel,
    this.description,
    this.ingredients = const [],
    required this.calories,
    required this.dailyGoal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.micronutrients,
    this.isSaving = false,
    this.errorMessage,
    this.onClose,
    this.onEdit,
    this.onSave,
  });

  final String title;
  final String subtitle;
  final Widget photo;
  final String mealName;
  final String servingLabel;
  final String portionHint;
  final Widget? portionPicker;
  final String cardLabel;
  final String? confirmLabel;
  final String? description;
  final List<FoodIngredientItem> ingredients;
  final String calories;
  final String dailyGoal;
  final String protein;
  final String carbs;
  final String fat;
  final List<MicronutrientProgress> micronutrients;
  final bool isSaving;
  final String? errorMessage;
  final VoidCallback? onClose;
  final VoidCallback? onEdit;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final portionPicker = this.portionPicker;
    final confirmLabel = this.confirmLabel;

    return AppSheetPanel(
      title: title,
      subtitle: subtitle,
      onClose: isSaving ? null : onClose,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (portionPicker != null) ...[
            const SectionLabel(label: 'How much did you eat?'),
            SizedBox(height: AppSpacing.xs),
            Text(
              portionHint,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            portionPicker,
            SizedBox(height: AppSpacing.xl3),
          ],
          DetectedMealCard(
            label: cardLabel,
            description: description,
            ingredients: ingredients,
            photo: photo,
            mealName: mealName,
            servingLabel: servingLabel,
            calories: calories,
            dailyGoal: dailyGoal,
            protein: protein,
            carbs: carbs,
            fat: fat,
            micronutrients: micronutrients,
          ),
        ],
      ),
      footer: confirmLabel == null
          ? null
          : FoodSheetActions(
              secondaryLabel: 'Edit Meal',
              secondaryIcon: AppIcons.edit,
              onSecondary: onEdit,
              primaryLabel: confirmLabel,
              primaryIcon: AppIcons.check,
              onPrimary: onSave,
              isLoading: isSaving,
              errorMessage: errorMessage,
            ),
    );
  }
}
