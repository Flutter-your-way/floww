import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/nutrition/models/nutrition_day.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/models/nutrition_view_data.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/nutrition_labels.dart';
import 'package:floww/core/nutrition/view_models/water_log_view_model.dart';

class WaterIntakeViewModel extends ChangeNotifier {
  WaterIntakeViewModel(this._logService, this._date, this._goal)
    : _day = NutritionDay(date: _date, goal: _goal) {
    _subscription = _logService
        .watchLogs(_date, AppDateUtils.addDays(_date, 1))
        .listen((logs) {
          _day = NutritionDay(
            date: _date,
            goal: _goal,
            foodLogs: logs.foods,
            waterLogs: logs.waters,
          );
          notifyListeners();
        }, onError: (Object error) => debugPrint('water watch failed: $error'));
  }

  final NutritionLogService _logService;
  final DateTime _date;
  final NutritionGoal _goal;
  NutritionDay _day;
  String? _errorMessage;
  StreamSubscription<NutritionLogs>? _subscription;
  bool _disposed = false;

  bool get canEdit => !_date.isBefore(AppDateUtils.dateOnly(DateTime.now()));

  WaterLogViewModel newLog() => WaterLogViewModel(_logService, _date);

  String get intakeLabel => 'Intake';

  String? get errorMessage => _errorMessage;

  String get goalLabel =>
      '${NutritionLabels.liters(_goal.waterMl.toDouble())}L';

  String get remainingLabel =>
      '${NutritionLabels.liters(math.max(0, _goal.waterMl - _day.waterMl))}L';

  String get consumedLabel => NutritionLabels.liters(_day.waterMl);

  double get progress => _day.waterMl / _goal.waterMl;

  String get percentLabel =>
      '${NutritionLabels.percent(progress)} of daily goal';

  String? get foodWaterLabel => _day.foodWaterMl > 0
      ? '${NutritionLabels.number(_day.foodWaterMl)} ml'
      : null;

  List<WaterLogItem> get logs => [
    for (final log in _day.waterLogs)
      WaterLogItem(
        id: log.id,
        amountLabel: '${NutritionLabels.number(log.amountMl)} ml',
        timeLabel: AppDateUtils.time(log.loggedAt),
      ),
  ];

  bool get hasEntries => _day.waterLogs.isNotEmpty || _day.foodWaterMl > 0;

  String get logTitle => switch (AppDateUtils.relativeDay(_date)) {
    'Today' => 'Today\'s Log',
    'Yesterday' => 'Yesterday\'s Log',
    _ => 'Water Log',
  };

  String get emptyLogMessage => canEdit
      ? 'No water logged yet. Tap Intake to log some.'
      : 'No water was logged on this day.';

  String get tipMessage =>
      'Drinking water before meals can reduce calorie intake. Aim for a glass '
      '30 minutes before each meal.';

  Future<void> delete(String id) async {
    if (!canEdit) return;
    try {
      await _logService.deleteWaterLog(id);
    } on NutritionLogException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
