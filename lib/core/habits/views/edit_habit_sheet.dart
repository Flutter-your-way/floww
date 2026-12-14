import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_header.dart';
import 'package:floww/core/habits/models/habit.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/view_models/habit_details_view_model.dart';
import 'package:floww/core/habits/view_models/habit_labels.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/views/habit_option_sheet.dart';
import 'package:floww/core/habits/widgets/habit_metric_selector.dart';
import 'package:floww/core/habits/widgets/habit_rules_fields.dart';
import 'package:floww/core/habits/widgets/habit_text_field.dart';
import 'package:floww/config/constants/app_icons.dart';

class EditHabitSheet extends StatefulWidget {
  const EditHabitSheet({super.key});

  static Future<void> show({
    required BuildContext context,
    required HabitDetailsViewModel viewModel,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ChangeNotifierProvider.value(
        value: viewModel,
        child: const EditHabitSheet(),
      ),
    );
  }

  @override
  State<EditHabitSheet> createState() => _EditHabitSheetState();
}

class _EditHabitSheetState extends State<EditHabitSheet> {
  late final HabitDetailsViewModel _viewModel;
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _target;
  late final HabitRulesViewModel _rules;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<HabitDetailsViewModel>();
    _name = TextEditingController(text: _viewModel.initialName);
    _description = TextEditingController(text: _viewModel.initialDescription);
    _target = TextEditingController(text: _viewModel.initialTarget);
    _rules = HabitRulesViewModel(
      metric: _viewModel.initialMetric,
      goalType: _viewModel.initialGoalType,
      schedule: _viewModel.initialSchedule,
      source: _viewModel.initialSource,
      reminderMinutes: _viewModel.initialReminderMinutes,
      quitDays: _viewModel.initialQuitDays,
      startDate: _viewModel.initialStartsOn,
      endDate: _viewModel.initialEndDate,
    )..addListener(_onRulesChanged);
  }

  void _onRulesChanged() => setState(() {});

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _target.dispose();
    _rules
      ..removeListener(_onRulesChanged)
      ..dispose();
    super.dispose();
  }

  double? get _targetValue => double.tryParse(_target.text.trim());

  bool get _canSubmit =>
      _name.text.trim().isNotEmpty &&
      _rules.isValidTarget(_targetValue) &&
      _rules.isValidDateRange;

  void _selectMetric(String id) {
    final metric = HabitMetric.values
        .where((metric) => metric.name == id)
        .firstOrNull;
    if (metric != null) _rules.selectMetric(metric);
  }

  void _openMetrics() {
    HapticManager.light();
    HabitOptionSheet.show(
      context: context,
      title: _viewModel.targetLabel,
      subtitle: _viewModel.metricSheetSubtitle,
      items: [
        for (final metric in HabitMetric.values)
          HabitOptionItem(id: metric.name, label: HabitLabels.unit(metric)),
      ],
      selectedId: _rules.metric.name,
      onSelect: _selectMetric,
    );
  }

  void _submit() {
    if (!_canSubmit) return;
    HapticManager.success();
    final description = _description.text.trim();
    _viewModel.saveHabit(
      HabitDraft(
        title: _name.text.trim(),
        target: _rules.resolveTarget(_targetValue),
        metric: _rules.metric,
        schedule: _rules.schedule,
        goalType: _rules.goalType,
        source: _rules.source,
        reminder: _rules.reminder,
        description: description.isEmpty ? null : description,
        quitDays: _rules.quitDays,
        startDate: _rules.isStartDateEdited
            ? _rules.startDate
            : _viewModel.initialStartDate,
        endDate: _rules.endDate,
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheet(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(
                title: _viewModel.editSheetTitle,
                subtitle: _viewModel.editSheetSubtitle,
              ),
              SizedBox(height: AppSpacing.xl),
              AppSheetFieldLabel(label: _viewModel.nameLabel),
              SizedBox(height: AppSpacing.md),
              HabitTextField(
                controller: _name,
                hint: _viewModel.nameHint,
                onChanged: (value) => setState(() {}),
              ),
              SizedBox(height: AppSpacing.xl),
              AppSheetFieldLabel(label: _viewModel.descriptionLabel),
              SizedBox(height: AppSpacing.md),
              HabitTextField(
                controller: _description,
                hint: _viewModel.descriptionHint,
                onChanged: (value) => setState(() {}),
              ),
              if (_rules.showsTarget) ...[
                SizedBox(height: AppSpacing.xl),
                AppSheetFieldLabel(label: _viewModel.targetLabel),
                SizedBox(height: AppSpacing.md),
                HabitTextField(
                  controller: _target,
                  hint: _viewModel.targetHint,
                  isNumeric: true,
                  onChanged: (value) => setState(() {}),
                  trailing: HabitMetricSelector(
                    label: HabitLabels.unit(_rules.metric),
                    onPressed: _openMetrics,
                  ),
                ),
              ],
              SizedBox(height: AppSpacing.xl),
              ChangeNotifierProvider.value(
                value: _rules,
                child: const HabitRulesFields(),
              ),
              SizedBox(height: AppSpacing.xl),
              PillButton(
                label: _viewModel.submitLabel,
                icon: AppIcons.check,
                height: AppSizes.s44,
                onPressed: _canSubmit ? _submit : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
