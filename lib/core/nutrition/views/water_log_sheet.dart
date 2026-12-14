import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/config/widgets/text_field/compact_text_field.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/water_log_view_model.dart';
import 'package:floww/core/nutrition/widgets/food_sheet_actions.dart';
import 'package:floww/core/nutrition/widgets/nutrient_ruler_picker.dart';
import 'package:floww/core/nutrition/widgets/nutrition_colors.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class WaterLogSheet extends StatelessWidget {
  const WaterLogSheet({super.key});

  static Future<void> show(BuildContext context, {required DateTime date}) =>
      present(context, () => WaterLogViewModel(NutritionLogService(), date));

  static Future<void> present(
    BuildContext context,
    WaterLogViewModel Function() create,
  ) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => create(),
        child: const WaterLogSheet(),
      ),
    );
  }

  Future<void> _save(WaterLogViewModel viewModel) async {
    final saved = await viewModel.save();
    if (saved) NavigationService.instance.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WaterLogViewModel>(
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
                NutrientRulerPicker(
                  value: viewModel.value,
                  scale: viewModel.scale,
                  unit: viewModel.unit,
                  fill: WaterLogViewModel.nutrient.fillOf(context),
                  onChanged: viewModel.setValue,
                ),
                SizedBox(height: AppSpacing.lg),
                AppChipTabs<double>(
                  items: viewModel.presets,
                  selected: viewModel.value,
                  labelOf: viewModel.presetLabelOf,
                  onSelected: viewModel.setValue,
                ),
                SizedBox(height: AppSpacing.lg),
                CompactTextField(
                  key: ValueKey(viewModel.fieldEpoch),
                  hintText: viewModel.typeHint,
                  icon: AppIcons.water,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: viewModel.setTyped,
                  onSubmitted: (_) => _save(viewModel),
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
