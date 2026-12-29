import 'package:flutter/foundation.dart';

import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/view_models/habit_look_view_model.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';

class CustomHabitViewModel extends ChangeNotifier {
  CustomHabitViewModel(this._rules, this._look);

  final HabitRulesViewModel _rules;
  final HabitLookViewModel _look;

  String _name = '';
  String _description = '';
  String _target = '';

  String get title => 'Custom Habit';

  String get subtitle => 'Build, limit or quit something on your terms';

  String get submitLabel => 'Add Habit';

  double? get _targetValue => double.tryParse(_target.trim());

  bool get canSubmit =>
      _name.trim().isNotEmpty &&
      _rules.isValidTarget(_targetValue) &&
      _rules.isValidDateRange;

  void updateName(String value) {
    _name = value;
    notifyListeners();
  }

  void updateDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void updateTarget(String value) {
    _target = value;
    notifyListeners();
  }

  HabitDraft? buildDraft() {
    if (!canSubmit) return null;
    final description = _description.trim();
    return HabitDraft(
      title: _name.trim(),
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
      startDate: _rules.startDate,
      endDate: _rules.endDate,
    );
  }
}
