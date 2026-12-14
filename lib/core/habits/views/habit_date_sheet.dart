import 'package:flutter/material.dart';

import 'package:floww/config/widgets/sheets/app_date_sheet.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/views/habit_option_sheet.dart';

class HabitDateSheet {
  HabitDateSheet._();

  static Future<void> showStart({
    required BuildContext context,
    required HabitRulesViewModel rules,
  }) async {
    final picked = await AppDateSheet.show(
      context,
      title: rules.startDateSheetTitle,
      initialDate: rules.startDate,
      firstDate: rules.startPickerFirstDate,
      lastDate: rules.startPickerLastDate,
    );
    if (picked != null) rules.setStartDate(picked);
  }

  static Future<void> showEnd({
    required BuildContext context,
    required HabitRulesViewModel rules,
  }) async {
    String? selected;
    await HabitOptionSheet.show(
      context: context,
      title: rules.endDateLabel,
      subtitle: rules.endDateSheetSubtitle,
      items: rules.endDateItems,
      selectedId: rules.endDateId,
      onSelect: (id) {
        selected = id;
        rules.selectEndDateId(id);
      },
    );
    final id = selected;
    if (id == null || !rules.isPickEndDate(id) || !context.mounted) return;
    final picked = await AppDateSheet.show(
      context,
      title: rules.endDateSheetTitle,
      initialDate: rules.endPickerInitialDate,
      firstDate: rules.endPickerFirstDate,
      lastDate: rules.endPickerLastDate,
    );
    if (picked != null) rules.setEndDate(picked);
  }
}
