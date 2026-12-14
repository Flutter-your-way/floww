import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';
import 'package:floww/core/flow_score/services/strain_meter.dart';
import 'package:floww/core/nutrition/models/food_log.dart';
import 'package:floww/core/nutrition/models/nutrition_goal.dart';
import 'package:floww/core/nutrition/models/water_log.dart';
import 'package:floww/core/profile/models/profile_account.dart';

class FlowwInputsBuilder {
  const FlowwInputsBuilder._();

  static FlowwInputs of({
    required DateTime date,
    required ProfileAccount account,
    required NutritionGoal goal,
    required List<HealthDayLog> health,
    required List<FoodLog> foods,
    required List<WaterLog> waters,
    required List<WorkoutSessionEntity> sessions,
    required List<DailyFlowEntry> flowHistory,
    WorkoutPlanEntity? plan,
    bool isRestDay = false,
  }) {
    final today = AppDateUtils.dateOnly(date);
    final plannedMinutes = plan == null || plan.durationMinutes <= 0
        ? null
        : plan.durationMinutes;
    final days = account.trainingDaysPerWeek;

    return FlowwInputs(
      today: today,
      now: date,
      health: health,
      foodDays: foodDaysOf(foods, today),
      waterMl: waters
          .where((log) => AppDateUtils.isSameDay(log.loggedAt, today))
          .fold<double>(0, (total, log) => total + log.amountMl),
      calorieTarget: goal.calories,
      proteinTarget: goal.proteinG,
      waterTargetMl: goal.waterMl,
      sleepNeedHours: account.sleepTargetHours,
      stepsTarget: account.stepsTarget,
      sessions: sessionLoadsOf(sessions),
      plannedMinutes: plannedMinutes,
      planDailyLoad: days == null || days <= 0
          ? null
          : days *
                (plannedMinutes ?? StrainMeter.defaultPlannedMinutes) *
                FlowwRules.defaultEffort /
                DateTime.daysPerWeek,
      isRestDay: isRestDay,
      memberSince: account.memberSince?.toLocal(),
      recentStates: recentStatesOf(flowHistory, today),
      wakeState: _entryOn(flowHistory, today)?.wakeState,
    );
  }

  static List<FlowFoodDay> foodDaysOf(List<FoodLog> foods, DateTime today) {
    final days = <FlowFoodDay>[];
    for (var offset = 0; offset < FlowwRules.foodWindowDays; offset++) {
      final day = AppDateUtils.addDays(today, -offset);
      var calories = 0.0;
      var protein = 0.0;
      var meals = 0;
      var quality = 0.0;
      for (final log in foods) {
        if (!AppDateUtils.isSameDay(log.loggedAt, day)) continue;
        calories += log.macros.calories;
        protein += log.macros.proteinG;
        quality += log.food.healthScore;
        meals++;
      }
      if (meals == 0) continue;
      days.add(
        FlowFoodDay(
          date: day,
          calories: calories,
          proteinG: protein,
          mealCount: meals,
          qualityTotal: quality,
        ),
      );
    }
    return days;
  }

  static List<FlowSessionLoad> sessionLoadsOf(
    List<WorkoutSessionEntity> sessions,
  ) => [
    for (final session in sessions)
      if (session.status == WorkoutSessionStatus.completed)
        FlowSessionLoad(
          date: AppDateUtils.dateOnly(session.date),
          minutes: session.durationSeconds / Duration.secondsPerMinute,
          creditShare: session.plannedSets > 0
              ? (session.creditedSets / session.plannedSets).clamp(0.0, 1.0)
              : 1,
          rpe: session.rpe?.toDouble(),
        ),
  ];

  static List<AppThemeMode> recentStatesOf(
    List<DailyFlowEntry> history,
    DateTime today,
  ) {
    final states = <AppThemeMode>[];
    for (var offset = 1; offset <= FlowwRules.restoreStreakDays; offset++) {
      final entry = _entryOn(history, AppDateUtils.addDays(today, -offset));
      final state = entry?.state;
      if (state == null) break;
      states.add(state);
    }
    return states;
  }

  static DailyFlowEntry? _entryOn(List<DailyFlowEntry> history, DateTime day) {
    for (final entry in history) {
      if (AppDateUtils.isSameDay(entry.date, day)) return entry;
    }
    return null;
  }
}
