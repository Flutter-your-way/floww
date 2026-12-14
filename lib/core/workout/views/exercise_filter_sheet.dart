import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/workout/view_models/exercise_library_view_model.dart';
import 'package:floww/core/workout/widgets/selectable_chip.dart';

class ExerciseFilterSheet extends StatelessWidget {
  const ExerciseFilterSheet({super.key});

  static Future<void> show({
    required BuildContext context,
    required ExerciseLibraryViewModel viewModel,
  }) {
    HapticManager.selection();
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: const ExerciseFilterSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExerciseLibraryViewModel>(
      builder: (context, viewModel, child) {
        final scopes = viewModel.scopeFilters;
        final equipment = viewModel.equipmentFilters;

        return AppFloatingSheet(
          child: AppSheetPanel(
            title: viewModel.filterSheetTitle,
            icon: AppIcons.filter,
            onClose: () => Navigator.of(context).maybePop(),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(label: viewModel.showTitle),
                SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final scope in scopes)
                      SelectableChip(
                        label: scope.label,
                        isSelected: scope.isSelected,
                        onTap: () {
                          HapticManager.selection();
                          viewModel.selectScope(scope.value);
                        },
                      ),
                  ],
                ),
                SizedBox(height: AppSpacing.xl),
                SectionLabel(label: viewModel.equipmentTitle),
                SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.md,
                  children: [
                    for (final item in equipment)
                      SelectableChip(
                        label: item.label,
                        isSelected: item.isSelected,
                        onTap: () {
                          HapticManager.selection();
                          viewModel.selectEquipment(item.value);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
