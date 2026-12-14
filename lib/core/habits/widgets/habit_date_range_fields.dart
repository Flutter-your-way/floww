import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/sheets/app_sheet_header.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/views/habit_date_sheet.dart';
import 'package:floww/core/habits/widgets/habit_chevron_button.dart';

class HabitDateRangeFields extends StatelessWidget {
  const HabitDateRangeFields({super.key, required this.rules});

  final HabitRulesViewModel rules;

  void _openStart(BuildContext context) {
    HapticManager.light();
    HabitDateSheet.showStart(context: context, rules: rules);
  }

  void _openEnd(BuildContext context) {
    HapticManager.light();
    HabitDateSheet.showEnd(context: context, rules: rules);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _HabitDateField(
                label: rules.startDateLabel,
                value: rules.startDateValueLabel,
                onPressed: () => _openStart(context),
              ),
            ),
            if (rules.showsEndDate) ...[
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: _HabitDateField(
                  label: rules.endDateLabel,
                  value: rules.endDateValueLabel,
                  onPressed: () => _openEnd(context),
                ),
              ),
            ],
          ],
        ),
        if (rules.hasDateRangeError) ...[
          SizedBox(height: AppSpacing.md),
          Text(
            rules.dateRangeError,
            style: AppTypography.bodySmallMedium.copyWith(
              color: context.colors.destructive,
            ),
          ),
        ],
      ],
    );
  }
}

class _HabitDateField extends StatelessWidget {
  const _HabitDateField({
    required this.label,
    required this.value,
    required this.onPressed,
  });

  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSheetFieldLabel(label: label),
        SizedBox(height: AppSpacing.md),
        Align(
          alignment: Alignment.centerLeft,
          child: HabitChevronButton(label: value, onPressed: onPressed),
        ),
      ],
    );
  }
}
