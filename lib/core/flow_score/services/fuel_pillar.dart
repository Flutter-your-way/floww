import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';

class FuelPillar {
  const FuelPillar();

  FuelReading of(FlowwInputs inputs) {
    final target = inputs.calorieTarget;
    if (target <= 0) return FuelReading.empty;
    final day = dayOn(inputs.foodDays, inputs.today);
    if (day == null || !isLogged(day, target)) return FuelReading.empty;

    final protein = inputs.proteinTarget > 0
        ? _share(
            day.proteinG / (inputs.proteinTarget * FlowwRules.proteinFullShare),
          )
        : null;
    final calories = caloriePointsOf(day.calories, target);
    final water = inputs.waterTargetMl > 0
        ? _share(
            inputs.waterMl / (inputs.waterTargetMl * FlowwRules.waterFullShare),
          )
        : null;
    final quality = day.qualityAverage;
    final mealQuality = quality == null
        ? null
        : _share(quality / FlowwRules.maxMealQuality);

    var total = 0.0;
    var weight = 0.0;
    void add(int? points, double share) {
      if (points == null) return;
      total += points * share;
      weight += share;
    }

    add(protein, FlowwRules.proteinWeight);
    add(calories, FlowwRules.caloriesWeight);
    add(water, FlowwRules.waterWeight);
    add(mealQuality, FlowwRules.mealQualityWeight);

    return FuelReading(
      score: (total / weight).round(),
      protein: protein ?? 0,
      calories: calories,
      water: water ?? 0,
      mealQuality: mealQuality,
      logged: true,
    );
  }

  static bool foodRecent(FlowwInputs inputs) {
    if (inputs.calorieTarget <= 0) {
      return inputs.foodDays.any((day) => day.mealCount > 0);
    }
    final from = AppDateUtils.addDays(
      inputs.today,
      -(FlowwRules.foodWindowDays - 1),
    );
    return inputs.foodDays.any((day) {
      final date = AppDateUtils.dateOnly(day.date);
      return !date.isBefore(from) &&
          !date.isAfter(inputs.today) &&
          isLogged(day, inputs.calorieTarget);
    });
  }

  static bool isLogged(FlowFoodDay day, int target) =>
      day.calories >= target * FlowwRules.fuelLoggedShare;

  static FlowFoodDay? dayOn(List<FlowFoodDay> days, DateTime date) {
    for (final day in days) {
      if (AppDateUtils.isSameDay(day.date, date)) return day;
    }
    return null;
  }

  static int caloriePointsOf(double calories, int target) {
    final offset = (calories / target - 1) * 100;
    final percent = offset.round();
    final band = (FlowwRules.calorieBand * 100).round();
    final underZero = (FlowwRules.calorieUnderZero * 100).round();
    final overZero = (FlowwRules.calorieOverZero * 100).round();
    if (percent.abs() <= band) return 100;
    if (percent < 0) {
      if (-percent >= underZero) return 0;
      return ((underZero + percent) / (underZero - band) * 100).round();
    }
    if (percent >= overZero) return 0;
    return ((overZero - percent) / (overZero - band) * 100).round();
  }

  static int _share(double ratio) =>
      ratio.isFinite ? (ratio.clamp(0.0, 1.0) * 100).round() : 0;
}
