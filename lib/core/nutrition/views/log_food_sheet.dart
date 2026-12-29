import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/config/widgets/text_field/compact_text_field.dart';
import 'package:floww/core/nutrition/models/food_log_method.dart';
import 'package:floww/core/nutrition/models/food_model.dart';
import 'package:floww/core/nutrition/models/food_review_kind.dart';
import 'package:floww/core/nutrition/models/meal_type.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/log_food_view_model.dart';
import 'package:floww/core/nutrition/views/food_scan_result_sheet.dart';
import 'package:floww/core/nutrition/widgets/logged_food_row.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class LogFoodSheet extends StatelessWidget {
  const LogFoodSheet({super.key});

  static Future<void> show(
    BuildContext context, {
    required DateTime date,
    required MealType meal,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => LogFoodViewModel(NutritionLogService(), date, meal),
        child: const LogFoodSheet(),
      ),
    );
  }

  Future<void> _submit(BuildContext context, LogFoodViewModel viewModel) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final food = await viewModel.estimate();
    if (!context.mounted) return;
    if (food != null) {
      final logged = await _review(
        context,
        viewModel,
        food,
        viewModel.meal,
        FoodReviewKind.typed,
      );
      if (logged) viewModel.markLogged(food.id);
      return;
    }
    if (!viewModel.isQuotaReached) return;
    final access = context.read<PremiumAccessProvider>();
    if (!access.hasAccess) access.openUpgrade();
  }

  Future<bool> _review(
    BuildContext context,
    LogFoodViewModel viewModel,
    FoodModel food,
    MealType meal,
    FoodReviewKind kind,
  ) async {
    final goal = await viewModel.goal;
    if (!context.mounted) return false;
    return FoodScanResultSheet.show(
      context,
      food: food,
      goal: goal,
      date: viewModel.date,
      meal: meal,
      kind: kind,
      logService: viewModel.logService,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LogFoodViewModel>(
      builder: (context, viewModel, child) {
        final errorMessage = viewModel.errorMessage;
        final logged = viewModel.logged;

        return AppFloatingSheet(
          child: AppSheetPanel(
            title: FoodLogMethod.describe.label,
            subtitle: 'Type what you ate. You see a summary before it logs.',
            onClose: () => NavigationService.instance.pop(),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppChipTabs<MealType>(
                  items: viewModel.meals,
                  selected: viewModel.meal,
                  labelOf: (meal) => meal.shortLabel,
                  onSelected: viewModel.selectMeal,
                ),
                SizedBox(height: AppSpacing.lg),
                IgnorePointer(
                  ignoring: viewModel.isEstimating,
                  child: CompactTextField(
                    key: ValueKey(viewModel.inputRevision),
                    hintText: 'e.g. 2 eggs and toast',
                    icon: AppIcons.insight,
                    autofocus: viewModel.inputRevision == 0,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        LogFoodViewModel.maxLength,
                      ),
                    ],
                    onChanged: viewModel.updateText,
                    onSubmitted: (_) => _submit(context, viewModel),
                  ),
                ),
                if (errorMessage != null) ...[
                  SizedBox(height: AppSpacing.md),
                  Text(
                    errorMessage,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colors.destructiveBorder,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.lg),
                PillButton(
                  label: 'Log Food',
                  icon: AppIcons.plus,
                  isLoading: viewModel.isEstimating,
                  onPressed: viewModel.canSubmit || viewModel.isEstimating
                      ? () => _submit(context, viewModel)
                      : null,
                ),
                if (logged.isNotEmpty) SizedBox(height: AppSpacing.sm),
                for (final log in logged) ...[
                  if (log != logged.first)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: context.colors.borderSubtle,
                    ),
                  LoggedFoodRow(
                    key: ValueKey(log.id),
                    name: log.food.name,
                    detailLabel: viewModel.detailLabelOf(log),
                    macrosLabel: viewModel.macrosLabelOf(log),
                    caloriesLabel: viewModel.caloriesLabelOf(log),
                    onTap: () => _review(
                      context,
                      viewModel,
                      log.food,
                      log.mealType,
                      FoodReviewKind.logged,
                    ),
                    onRemove: () => viewModel.remove(log.id),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
