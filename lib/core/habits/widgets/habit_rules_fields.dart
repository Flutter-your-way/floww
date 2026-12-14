import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/sheets/app_sheet_header.dart';
import 'package:floww/config/widgets/tabs/app_chip_tabs.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/views/habit_option_sheet.dart';
import 'package:floww/core/habits/views/habit_reminder_sheet.dart';
import 'package:floww/core/habits/widgets/habit_chevron_button.dart';
import 'package:floww/core/habits/widgets/habit_date_range_fields.dart';
import 'package:floww/config/widgets/buttons/select_buttons/weekday_picker.dart';

class HabitRulesFields extends StatelessWidget {
  const HabitRulesFields({super.key});

  void _openSchedule(BuildContext context, HabitRulesViewModel rules) {
    HapticManager.light();
    HabitOptionSheet.show(
      context: context,
      title: rules.scheduleLabel,
      subtitle: rules.scheduleSheetSubtitle,
      items: rules.scheduleItems,
      selectedId: rules.scheduleId,
      onSelect: rules.selectSchedule,
    );
  }

  void _openSource(BuildContext context, HabitRulesViewModel rules) {
    HapticManager.light();
    HabitOptionSheet.show(
      context: context,
      title: rules.sourceLabel,
      subtitle: rules.sourceSheetSubtitle,
      items: rules.sourceItems,
      selectedId: rules.source.name,
      onSelect: rules.selectSource,
    );
  }

  void _openQuitDays(BuildContext context, HabitRulesViewModel rules) {
    HapticManager.light();
    HabitOptionSheet.show(
      context: context,
      title: rules.quitDaysLabel,
      subtitle: rules.quitDaysSheetSubtitle,
      items: rules.quitDayItems,
      selectedId: '${rules.selectedQuitDays}',
      onSelect: rules.selectQuitDaysId,
    );
  }

  void _openReminder(BuildContext context, HabitRulesViewModel rules) {
    HapticManager.light();
    HabitReminderSheet.show(context: context, rules: rules);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitRulesViewModel>(
      builder: (context, rules, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetFieldLabel(label: rules.goalLabel),
            SizedBox(height: AppSpacing.md),
            AppChipTabs<HabitGoalChoice>(
              items: rules.goalChoices,
              selected: rules.goalChoice,
              labelOf: rules.labelOfGoalChoice,
              onSelected: (choice) {
                HapticManager.selection();
                rules.selectGoalChoice(choice);
              },
            ),
            if (rules.isQuit) ...[
              SizedBox(height: AppSpacing.xl),
              AppSheetFieldLabel(label: rules.quitDaysLabel),
              SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: HabitChevronButton(
                  label: rules.quitDaysValueLabel,
                  onPressed: () => _openQuitDays(context, rules),
                ),
              ),
            ],
            if (rules.showsSchedule) ...[
              SizedBox(height: AppSpacing.xl),
              AppSheetFieldLabel(label: rules.scheduleLabel),
              SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: HabitChevronButton(
                  label: rules.scheduleValueLabel,
                  onPressed: () => _openSchedule(context, rules),
                ),
              ),
            ],
            if (rules.showsWeekdays) ...[
              SizedBox(height: AppSpacing.lg),
              WeekdayPicker(
                items: rules.weekdayItems,
                onToggle: rules.toggleWeekday,
              ),
            ],
            SizedBox(height: AppSpacing.xl),
            HabitDateRangeFields(rules: rules),
            SizedBox(height: AppSpacing.xl),
            AppSheetFieldLabel(label: rules.reminderLabel),
            SizedBox(height: AppSpacing.md),
            Align(
              alignment: Alignment.centerLeft,
              child: HabitChevronButton(
                label: rules.reminderValueLabel,
                onPressed: () => _openReminder(context, rules),
              ),
            ),
            if (rules.showsSource) ...[
              SizedBox(height: AppSpacing.xl),
              AppSheetFieldLabel(label: rules.sourceLabel),
              SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: HabitChevronButton(
                  label: rules.sourceValueLabel,
                  onPressed: () => _openSource(context, rules),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
