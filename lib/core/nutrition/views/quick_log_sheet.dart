import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrient_input.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/quick_log_view_model.dart';
import 'package:floww/core/nutrition/widgets/food_sheet_actions.dart';
import 'package:floww/core/nutrition/widgets/nutrient_input_grid.dart';
import 'package:floww/navigation/services/navigation_service.dart';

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
            title: 'Quick Log',
            subtitle: 'Add numbers without picking a food',
            onClose: viewModel.isSaving
                ? null
                : () => NavigationService.instance.pop(),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppChipTabs<MealType>(
                  items: viewModel.meals,
                  selected: viewModel.meal,
                  labelOf: (meal) => meal.shortLabel,
                  onSelected: viewModel.selectMeal,
                ),
                SizedBox(height: AppSpacing.xl3),
                const SectionLabel(label: 'Nutrients'),
                SizedBox(height: AppSpacing.md),
                NutrientInputGrid(
                  inputs: viewModel.inputs,
                  highlighted: true,
                  autofocus: viewModel.focus,
                  onChanged: viewModel.update,
                ),
              ],
            ),
            footer: FoodSheetActions(
              secondaryLabel: 'Cancel',
              secondaryIcon: Icons.close_rounded,
              onSecondary: () => NavigationService.instance.pop(),
              primaryLabel: 'Add to Log',
              primaryIcon: Icons.check_rounded,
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
