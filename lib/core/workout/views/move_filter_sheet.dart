import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/workout/view_models/move_library_view_model.dart';
import 'package:floww/core/workout/widgets/selectable_chip.dart';

class MoveFilterSheet extends StatelessWidget {
  const MoveFilterSheet({super.key, required this.viewModel});

  final MoveLibraryViewModel viewModel;

  static Future<void> show({
    required BuildContext context,
    required MoveLibraryViewModel viewModel,
  }) {
    HapticManager.selection();
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => MoveFilterSheet(viewModel: viewModel),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final groups = viewModel.filterGroups;

        return AppFloatingSheet(
          child: AppSheetPanel(
            title: viewModel.filterSheetTitle,
            icon: AppIcons.filter,
            onClose: () => Navigator.of(context).maybePop(),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < groups.length; i++) ...[
                  if (i > 0) SizedBox(height: AppSpacing.xl),
                  SectionLabel(label: groups[i].title),
                  SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (final option in groups[i].options)
                        SelectableChip(
                          label: option.label,
                          isSelected: option.isSelected,
                          onTap: () {
                            HapticManager.selection();
                            viewModel.selectFilter(groups[i].id, option.id);
                          },
                        ),
                    ],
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
