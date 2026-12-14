import 'dart:math' as math;

import 'package:floww/config/entities/health_day_entity.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';
import 'package:floww/core/flow_score/services/body_pillar.dart';

class BalancePillar {
  const BalancePillar();

  BalanceReading of(FlowwInputs inputs) {
    final ratio = loadRatioOf(inputs);
    final load = ratio == null ? null : loadPointsOf(ratio);
    final habits = _habitsOf(inputs);

    var total = 0.0;
    var weight = 0.0;
    if (load != null) {
      total += load * FlowwRules.loadWeight;
      weight += FlowwRules.loadWeight;
    }
    if (habits != null) {
      total += habits * FlowwRules.habitsWeight;
      weight += FlowwRules.habitsWeight;
    }
    if (weight == 0) return BalanceReading.empty;

    return BalanceReading(
      score: (total / weight).round(),
      load: load,
      habits: habits,
      ratio: ratio,
      spike: ratio != null && ratio > FlowwRules.ratioSpike,
    );
  }

  static int loadPointsOf(double ratio) {
    if (ratio > FlowwRules.ratioSpike) return FlowwRules.loadSpike;
    if (ratio > FlowwRules.ratioHigh) return FlowwRules.loadHigh;
    if (ratio < FlowwRules.ratioLow) return FlowwRules.loadUnder;
    return FlowwRules.bandTop;
  }

  static double dailyLoadOf(FlowwInputs inputs, DateTime day) {
    var minutes = 0.0;
    var load = 0.0;
    for (final session in inputs.sessions) {
      if (AppDateUtils.isSameDay(session.date, day)) {
        minutes += session.minutes;
        load += session.load;
      }
    }
    return load + extraLoadOf(BodyPillar.logOn(inputs.health, day), minutes);
  }

  static double extraLoadOf(HealthDayLog? log, double minutes) {
    final wearable = log?.workoutMinutes ?? 0;
    final extra = math.max(0.0, wearable - minutes);
    if (extra <= 0) return 0;
    final trimp = log?.workoutTrimp ?? 0;
    if (trimp > 0 && wearable > 0) {
      return trimp *
          extra /
          wearable *
          FlowwRules.defaultEffort /
          FlowwRules.trimpPerMinute;
    }
    return extra * FlowwRules.defaultEffort;
  }

  static double? loadRatioOf(FlowwInputs inputs) {
    final seed = inputs.planDailyLoad ?? 0;
    var acute = seed;
    var chronic = seed;
    DateTime? firstLoad;
    for (var offset = FlowwRules.loadWindowDays; offset >= 1; offset--) {
      final day = AppDateUtils.addDays(inputs.today, -offset);
      final load = dailyLoadOf(inputs, day);
      if (load > 0) firstLoad ??= day;
      acute =
          FlowwRules.acuteLambda * load + (1 - FlowwRules.acuteLambda) * acute;
      chronic =
          FlowwRules.chronicLambda * load +
          (1 - FlowwRules.chronicLambda) * chronic;
    }
    if (firstLoad == null && seed <= 0) return null;

    final plan = inputs.planDailyLoad;
    final young =
        firstLoad == null ||
        AppDateUtils.daysBetween(firstLoad, inputs.today) <
            FlowwRules.planWindowDays;
    if (young) {
      final floor = plan != null && plan > 0
          ? plan
          : _averageSince(inputs, firstLoad);
      chronic = math.max(chronic, floor);
    }
    if (chronic <= 0) return null;
    return (acute / chronic * 100).round() / 100;
  }

  static double _averageSince(FlowwInputs inputs, DateTime? first) {
    if (first == null) return 0;
    final days = AppDateUtils.daysBetween(first, inputs.today);
    if (days <= 0) return 0;
    var total = 0.0;
    for (var offset = days; offset >= 1; offset--) {
      total += dailyLoadOf(inputs, AppDateUtils.addDays(inputs.today, -offset));
    }
    return total / days;
  }

  int? _habitsOf(FlowwInputs inputs) {
    final target = inputs.stepsTarget ?? FlowwRules.defaultStepsTarget;
    var tracked = 0;
    var hits = 0;
    for (var offset = 1; offset <= FlowwRules.habitWindowDays; offset++) {
      final log = BodyPillar.logOn(
        inputs.health,
        AppDateUtils.addDays(inputs.today, -offset),
      );
      if (log == null || log.steps <= 0) continue;
      tracked++;
      if (log.steps >= target) hits++;
    }
    if (tracked == 0) return null;
    return (math.min(1, hits / FlowwRules.habitHitDays) * 100).round();
  }
}
