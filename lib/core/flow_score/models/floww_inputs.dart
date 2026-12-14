import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';

class FlowFoodDay {
  const FlowFoodDay({
    required this.date,
    required this.calories,
    required this.proteinG,
    this.mealCount = 0,
    this.qualityTotal = 0,
  });

  final DateTime date;
  final double calories;
  final double proteinG;
  final int mealCount;
  final double qualityTotal;

  double? get qualityAverage =>
      mealCount == 0 ? null : qualityTotal / mealCount;
}

class FlowSessionLoad {
  const FlowSessionLoad({
    required this.date,
    required this.minutes,
    this.creditShare = 1,
    this.rpe,
  });

  final DateTime date;
  final double minutes;
  final double creditShare;
  final double? rpe;

  double get load => minutes * (rpe ?? FlowwRules.defaultEffort);
}

class FlowwInputs {
  const FlowwInputs({
    required this.today,
    required this.now,
    this.health = const [],
    this.foodDays = const [],
    this.waterMl = 0,
    this.calorieTarget = 0,
    this.proteinTarget = 0,
    this.waterTargetMl = 0,
    this.sleepNeedHours,
    this.stepsTarget,
    this.sessions = const [],
    this.plannedMinutes,
    this.planDailyLoad,
    this.isRestDay = false,
    this.memberSince,
    this.recentStates = const [],
    this.wakeState,
  });

  final DateTime today;
  final DateTime now;
  final List<HealthDayLog> health;
  final List<FlowFoodDay> foodDays;
  final double waterMl;
  final int calorieTarget;
  final int proteinTarget;
  final int waterTargetMl;
  final double? sleepNeedHours;
  final double? stepsTarget;
  final List<FlowSessionLoad> sessions;
  final int? plannedMinutes;
  final double? planDailyLoad;
  final bool isRestDay;
  final DateTime? memberSince;
  final List<AppThemeMode> recentStates;
  final AppThemeMode? wakeState;
}
