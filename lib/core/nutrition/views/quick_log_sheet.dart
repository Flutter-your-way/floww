import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/config/widgets/tabs/app_glass_segmented_control.dart';
import 'package:floww/core/nutrition/widgets/nutrient_ruler_picker.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/quick_log_view_model.dart';
import 'package:floww/core/nutrition/widgets/food_sheet_actions.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class QuickLogSheet extends StatelessWidget {
  const QuickLogSheet({super.key});

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    FoodNutrient focus = FoodNutrient.calories,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => QuickLogViewModel(
          NutritionLogService(),
          date,
          MealType.forTime(DateTime.now()),
          focus,
        ),
        child: const QuickLogSheet(),
      ),
    );
  }

  Future<void> _save(QuickLogViewModel viewModel) async {
    final saved = await viewModel.save();
    if (saved) NavigationService.instance.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<QuickLogViewModel>(
      builder: (context, viewModel, child) {
        return AppFloatingSheet(
          child: AppSheetPanel(
            title: viewModel.title,
            subtitle: viewModel.subtitle,
            onClose: viewModel.isSaving
                ? null
                : () => NavigationService.instance.pop(),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppGlassSegmentedControl<MealType>(
                  items: viewModel.meals,
                  selected: viewModel.meal,
                  labelOf: (meal) => meal.shortLabel,
                  onSelected: viewModel.selectMeal,
                ),
                SizedBox(height: AppSpacing.xl3),
                NutrientRulerPicker(
                  value: viewModel.value,
                  scale: viewModel.scale,
                  unit: viewModel.unit,
                  fill: viewModel.focus.fillOf(context),
                  onChanged: viewModel.setValue,
                ),
                SizedBox(height: AppSpacing.lg),
                AppChipTabs<double>(
                  items: viewModel.scale.presets,
                  selected: viewModel.value,
                  labelOf: viewModel.presetLabelOf,
                  onSelected: viewModel.setValue,
                ),
              ],
            ),
            footer: FoodSheetActions(
              secondaryLabel: 'Cancel',
              secondaryIcon: AppIcons.close,
              onSecondary: () => NavigationService.instance.pop(),
              primaryLabel: 'Add to Log',
              primaryIcon: AppIcons.check,
              onPrimary: () => _save(viewModel),
              isLoading: viewModel.isSaving,
              errorMessage: viewModel.errorMessage,
            ),
          ),
        );
      },
    );
  }
}
