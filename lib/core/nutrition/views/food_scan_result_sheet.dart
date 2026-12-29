import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/food_review_kind.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/providers/food_photo_provider.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/food_scan_result_view_model.dart';
import 'package:floww/core/nutrition/widgets/food_meal_edit_panel.dart';
import 'package:floww/core/nutrition/widgets/food_photo.dart';
import 'package:floww/core/nutrition/widgets/food_scan_review_panel.dart';
import 'package:floww/core/nutrition/widgets/portion_picker.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class FoodScanResultSheet extends StatelessWidget {
  const FoodScanResultSheet({super.key});

  static Future<bool> show(
    BuildContext context, {
    required FoodModel food,
    required NutritionGoal goal,
    required DateTime date,
    MealType? meal,
    Uint8List? photo,
    NutritionLogService? logService,
    FoodReviewKind kind = FoodReviewKind.scan,
  }) async {
    final photos = context.read<FoodPhotoProvider>();
    final saved = await showAppFloatingSheet<bool>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => FoodScanResultViewModel(
          food,
          goal,
          logService ?? NutritionLogService(),
          date,
          meal: meal,
          photo: photo,
          photos: photos,
          kind: kind,
        ),
        child: const FoodScanResultSheet(),
      ),
    );
    return saved ?? false;
  }

  Future<void> _save(
    BuildContext context,
    FoodScanResultViewModel viewModel,
  ) async {
    final saved = await viewModel.addToLog();
    if (!saved || !context.mounted) return;
    HapticManager.success();
    NavigationService.instance.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FoodScanResultViewModel>(
      builder: (context, viewModel, child) {
        final onSave = viewModel.canSave
            ? () => _save(context, viewModel)
            : null;

        return PopScope(
          canPop: !viewModel.isSaving && !viewModel.isEditing,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && viewModel.isEditing && !viewModel.isSaving) {
              viewModel.finishEditing();
            }
          },
          child: AppFloatingSheet(
            child: viewModel.isEditing
                ? FoodMealEditPanel(
                    key: const ValueKey(FoodMealEditPanel),
                    mealName: viewModel.draftName,
                    subtitle: viewModel.editSubtitle,
                    macroInputs: viewModel.macroInputs,
                    microInputs: viewModel.microInputs,
                    onNameChanged: viewModel.updateName,
                    onNutrientChanged: viewModel.updateNutrient,
                    isSaving: viewModel.isSaving,
                    errorMessage: viewModel.errorMessage,
                    onClose: () => NavigationService.instance.pop(),
                    onBack: viewModel.finishEditing,
                    onSave: onSave,
                  )
                : FoodScanReviewPanel(
                    key: const ValueKey(FoodScanReviewPanel),
                    title: viewModel.title,
                    subtitle: viewModel.subtitle,
                    photo: FoodPhoto(
                      name: viewModel.food.name,
                      bytes: viewModel.photo,
                      size: AppSizes.s64,
                    ),
                    mealName: viewModel.mealName,
                    servingLabel: viewModel.servingLabel,
                    portionHint: viewModel.portionHint,
                    portionPicker: !viewModel.hasPortion
                        ? null
                        : PortionPicker(
                            portion: viewModel.portion,
                            onUnitSelected: viewModel.selectUnit,
                            onAmountChanged: viewModel.updateAmount,
                            onPresetSelected: viewModel.selectPreset,
                            onIncrement: viewModel.incrementPortion,
                            onDecrement: viewModel.decrementPortion,
                          ),
                    cardLabel: viewModel.kind.cardLabel,
                    confirmLabel: viewModel.kind.confirmLabel,
                    description: viewModel.description,
                    ingredients: viewModel.ingredients,
                    calories: viewModel.caloriesLabel,
                    dailyGoal: viewModel.dailyGoalLabel,
                    protein: viewModel.proteinLabel,
                    carbs: viewModel.carbsLabel,
                    fat: viewModel.fatLabel,
                    micronutrients: viewModel.micronutrients,
                    isSaving: viewModel.isSaving,
                    errorMessage: viewModel.errorMessage,
                    onClose: () => NavigationService.instance.pop(),
                    onEdit: viewModel.startEditing,
                    onSave: onSave,
                  ),
          ),
        );
      },
    );
  }
}
