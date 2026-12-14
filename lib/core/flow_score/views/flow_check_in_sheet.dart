import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/inputs/app_rating_row.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/flow_score/view_models/flow_check_in_view_model.dart';
import 'package:floww/config/widgets/chips/check_in_option_group.dart';

class FlowCheckInSheet extends StatelessWidget {
  const FlowCheckInSheet({super.key});

  static Future<void> show(
    BuildContext context, {
    required bool hasWearable,
    required FlowCheckInSaver onSave,
    FlowCheckIn? initial,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider(
        create: (_) => FlowCheckInViewModel(
          onSave,
          hasWearable: hasWearable,
          initial: initial,
        ),
        child: const FlowCheckInSheet(),
      ),
    );
  }

  Future<void> _save(BuildContext context, FlowCheckInViewModel model) async {
    HapticManager.success();
    final saved = await model.save();
    if (saved && context.mounted) Navigator.of(context).pop();
  }

  void _close(BuildContext context) {
    HapticManager.light();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FlowCheckInViewModel>(
      builder: (context, model, child) {
        final error = model.errorMessage;

        return AppFloatingSheet(
          child: AppSheetPanel(
            title: model.title,
            subtitle: model.subtitle,
            onClose: () => _close(context),
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final item in model.items) ...[
                  AppRatingRow(
                    statement: model.labelOf(item),
                    scale: FlowCheckInViewModel.scale,
                    labels: model.tileLabelsOf(item),
                    lowLabel: model.lowLabelOf(item),
                    highLabel: model.highLabelOf(item),
                    selected: model.answerOf(item),
                    dense: true,
                    onSelected: (value) {
                      HapticManager.selection();
                      model.answer(item, value);
                    },
                  ),
                  SizedBox(height: AppSpacing.lg),
                ],
                CheckInOptionGroup<FlowIllness>(
                  title: 'Any illness?',
                  options: FlowIllness.values,
                  perRow: FlowIllness.values.length,
                  labelOf: model.illnessLabelOf,
                  selected: model.illness,
                  onSelected: (value) {
                    HapticManager.selection();
                    model.setIllness(value);
                  },
                ),
                if (model.asksOutsideActivity) ...[
                  SizedBox(height: AppSpacing.lg),
                  CheckInOptionGroup<FlowOutsideActivity>(
                    title: 'Done anything active today?',
                    options: FlowOutsideActivity.values,
                    perRow: FlowOutsideActivity.values.length,
                    labelOf: model.outsideLabelOf,
                    selected: model.outsideActivity,
                    onSelected: (value) {
                      HapticManager.selection();
                      model.setOutsideActivity(value);
                    },
                  ),
                ],
                if (error != null) ...[
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    error,
                    style: AppTypography.bodySmallMedium.copyWith(
                      color: context.colors.destructive,
                    ),
                  ),
                ],
              ],
            ),
            footer: PillButton(
              label: 'Save check-in',
              icon: AppIcons.check,
              isLoading: model.isSaving,
              onPressed: model.canSave ? () => _save(context, model) : null,
            ),
          ),
        );
      },
    );
  }
}
