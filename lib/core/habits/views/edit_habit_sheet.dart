import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/view_models/habit_details_view_model.dart';
import 'package:floww/core/habits/view_models/habit_look_view_model.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/widgets/habit_form_panel.dart';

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
  late final HabitLookViewModel _look;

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
    _look = HabitLookViewModel(
      icon: _viewModel.habitIcon,
      color: _viewModel.habitColor,
      emoji: _viewModel.habitEmoji,
    );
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
    _look.dispose();
    super.dispose();
  }

  double? get _targetValue => double.tryParse(_target.text.trim());

  bool get _canSubmit =>
      _name.text.trim().isNotEmpty &&
      _rules.isValidTarget(_targetValue) &&
      _rules.isValidDateRange;

  void _submit() {
    if (!_canSubmit) return;
    final description = _description.text.trim();
    _viewModel.saveHabit(
      HabitDraft(
        title: _name.text.trim(),
        target: _rules.resolveTarget(_targetValue),
        metric: _rules.metric,
        icon: _look.icon,
        color: _look.color,
        emoji: _look.emoji,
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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _rules),
        ChangeNotifierProvider.value(value: _look),
      ],
      child: HabitFormPanel(
        title: _viewModel.editSheetTitle,
        subtitle: _viewModel.editSheetSubtitle,
        submitLabel: _viewModel.submitLabel,
        submitIcon: AppIcons.check,
        nameController: _name,
        descriptionController: _description,
        targetController: _target,
        onNameChanged: (value) => setState(() {}),
        onDescriptionChanged: (value) => setState(() {}),
        onTargetChanged: (value) => setState(() {}),
        onSubmit: _canSubmit ? _submit : null,
      ),
    );
  }
}
