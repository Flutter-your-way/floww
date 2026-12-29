import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/select_buttons/weekday_picker.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/views/habit_date_sheet.dart';
import 'package:floww/core/habits/views/habit_option_sheet.dart';
import 'package:floww/core/habits/views/habit_reminder_sheet.dart';
import 'package:floww/core/habits/widgets/habit_setting_row.dart';

class HabitRulesFields extends StatelessWidget {
  const HabitRulesFields({super.key});

  void _openSchedule(BuildContext context, HabitRulesViewModel rules) {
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
    HabitOptionSheet.show(
      context: context,
      title: rules.quitDaysLabel,
      subtitle: rules.quitDaysSheetSubtitle,
      items: rules.quitDayItems,
      selectedId: '${rules.selectedQuitDays}',
      onSelect: rules.selectQuitDaysId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitRulesViewModel>(
      builder: (context, rules, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HabitRulesCard(
            rows: [
              if (rules.isQuit)
                HabitSettingRow(
                  icon: AppIcons.goal,
                  label: rules.quitDaysLabel,
                  value: rules.quitDaysValueLabel,
                  onPressed: () => _openQuitDays(context, rules),
                ),
              if (rules.showsSchedule)
                HabitSettingRow(
                  icon: AppIcons.calendar,
                  label: rules.scheduleLabel,
                  value: rules.scheduleValueLabel,
                  onPressed: () => _openSchedule(context, rules),
                ),
              if (rules.showsWeekdays)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: WeekdayPicker(
                    items: rules.weekdayItems,
                    onToggle: rules.toggleWeekday,
                  ),
                ),
              HabitSettingRow(
                icon: AppIcons.play,
                label: rules.startDateLabel,
                value: rules.startDateValueLabel,
                onPressed: () =>
                    HabitDateSheet.showStart(context: context, rules: rules),
              ),
              if (rules.showsEndDate)
                HabitSettingRow(
                  icon: AppIcons.stop,
                  label: rules.endDateLabel,
                  value: rules.endDateValueLabel,
                  onPressed: () =>
                      HabitDateSheet.showEnd(context: context, rules: rules),
                ),
              HabitSettingRow(
                icon: AppIcons.bell,
                label: rules.reminderLabel,
                value: rules.reminderValueLabel,
                onPressed: () =>
                    HabitReminderSheet.show(context: context, rules: rules),
              ),
              if (rules.showsSource)
                HabitSettingRow(
                  icon: AppIcons.sync,
                  label: rules.sourceLabel,
                  value: rules.sourceValueLabel,
                  onPressed: () => _openSource(context, rules),
                ),
            ],
          ),
          if (rules.hasDateRangeError) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              rules.dateRangeError,
              style: AppTypography.bodySmallMedium.copyWith(
                color: context.colors.destructive,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HabitRulesCard extends StatelessWidget {
  const _HabitRulesCard({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundPrimary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              Divider(
                height: AppSizes.s1,
                thickness: AppSizes.s1,
                color: colors.borderSubtle,
              ),
            rows[index],
          ],
        ],
      ),
    );
  }
}
