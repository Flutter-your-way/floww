import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/inputs/app_unit_selector.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_header.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/widgets/habit_identity_card.dart';
import 'package:floww/core/habits/widgets/habit_look_fields.dart';
import 'package:floww/core/habits/widgets/habit_rules_fields.dart';
import 'package:floww/core/habits/widgets/habit_text_field.dart';

class HabitFormPanel extends StatelessWidget {
  const HabitFormPanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.submitIcon,
    required this.onSubmit,
    required this.onNameChanged,
    required this.onDescriptionChanged,
    required this.onTargetChanged,
    this.nameController,
    this.descriptionController,
    this.targetController,
  });

  final String title;
  final String subtitle;
  final String submitLabel;
  final IconData submitIcon;
  final VoidCallback? onSubmit;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onDescriptionChanged;
  final ValueChanged<String> onTargetChanged;
  final TextEditingController? nameController;
  final TextEditingController? descriptionController;
  final TextEditingController? targetController;

  @override
  Widget build(BuildContext context) {
    final rules = context.watch<HabitRulesViewModel>();

    return AppFloatingSheet(
      child: AppSheetPanel(
        title: title,
        subtitle: subtitle,
        onClose: () => Navigator.of(context).maybePop(),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HabitIdentityCard(
              nameHint: rules.nameHint,
              descriptionHint: rules.descriptionHint,
              nameController: nameController,
              descriptionController: descriptionController,
              onNameChanged: onNameChanged,
              onDescriptionChanged: onDescriptionChanged,
            ),
            const SizedBox(height: AppSpacing.xl),
            const HabitLookFields(),
            const SizedBox(height: AppSpacing.xl),
            AppSheetFieldLabel(label: rules.goalLabel),
            const SizedBox(height: AppSpacing.md),
            AppChipTabs<HabitGoalChoice>(
              items: rules.goalChoices,
              selected: rules.goalChoice,
              labelOf: rules.labelOfGoalChoice,
              onSelected: rules.selectGoalChoice,
            ),
            if (rules.showsTarget) ...[
              const SizedBox(height: AppSpacing.lg),
              HabitTextField(
                controller: targetController,
                hint: rules.targetHint,
                isNumeric: true,
                onChanged: onTargetChanged,
                trailing: AppUnitSelector<HabitMetric>(
                  value: rules.metric,
                  values: rules.metrics,
                  height: AppSizes.s32,
                  labelOf: rules.labelOfMetric,
                  onSelected: rules.selectMetric,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            const HabitRulesFields(),
          ],
        ),
        footer: PillButton(
          label: submitLabel,
          icon: submitIcon,
          onPressed: onSubmit == null
              ? null
              : () {
                  HapticManager.success();
                  onSubmit!();
                },
        ),
      ),
    );
  }
}
