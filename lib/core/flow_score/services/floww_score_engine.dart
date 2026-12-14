import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';
import 'package:floww/core/flow_score/services/balance_pillar.dart';
import 'package:floww/core/flow_score/services/body_pillar.dart';
import 'package:floww/core/flow_score/services/fuel_pillar.dart';
import 'package:floww/core/flow_score/services/strain_meter.dart';

class FlowwScoreEngine {
  const FlowwScoreEngine();

  static const BodyPillar _body = BodyPillar();
  static const FuelPillar _fuel = FuelPillar();
  static const BalancePillar _balance = BalancePillar();
  static const StrainMeter _strain = StrainMeter();

  static const double _blockingCost = 1000;
  static const double _capCost = 500;
  static const double _missingFoodCost = 400;
  static const double _missingBodyCost = 300;

  static int? scoreOf({int? body, int? fuel, int? balance, int debit = 0}) {
    var total = 0.0;
    var weight = 0.0;
    void add(int? value, double share) {
      if (value == null) return;
      total += value * share;
      weight += share;
    }

    add(body, FlowwRules.bodyWeight);
    add(fuel, FlowwRules.fuelWeight);
    add(balance, FlowwRules.balanceWeight);
    if (weight == 0) return null;
    return (total / weight - debit).round().clamp(0, 100);
  }

  static AppThemeMode stateOf({required int score, int? body}) {
    final band = FlowwRules.stateOf(score);
    if (body == null) return band;
    return FlowwRules.lower(band, FlowwRules.stateOf(body));
  }

  FlowwDay resolve(FlowwInputs inputs) {
    final body = _body.of(inputs);
    final fuel = _fuel.of(inputs);
    final balance = _balance.of(inputs);
    final strain = _strain.of(inputs);
    final score = scoreOf(
      body: body.score,
      fuel: fuel.score,
      balance: balance.score,
      debit: strain.debit,
    );

    final yesterday = AppDateUtils.addDays(inputs.today, -1);
    final dayBefore = AppDateUtils.addDays(inputs.today, -2);
    final yesterdayWarnings = _body.warningsOn(inputs, yesterday);
    final sameWarning = body.warnings.any(yesterdayWarnings.contains);
    final hardStop = body.illness || body.warnings.length >= 2 || sameWarning;
    final flagged = hardStop || body.warnings.isNotEmpty;
    final seeDoctor =
        flagged &&
        yesterdayWarnings.isNotEmpty &&
        _body.warningsOn(inputs, dayBefore).isNotEmpty;

    final confidence = _confidenceOf(inputs, body);
    final foodRecent = FuelPillar.foodRecent(inputs);
    final learningDay = _learningDayOf(inputs);

    final caps = <FlowCap>[];
    var state = score == null
        ? AppThemeMode.steady
        : stateOf(score: score, body: body.score);
    if (score == null) caps.add(FlowCap.noData);

    void cap(FlowCap reason, AppThemeMode ceiling) {
      if (FlowwRules.rankOf(state) <= FlowwRules.rankOf(ceiling)) return;
      state = ceiling;
      caps.add(reason);
    }

    if (body.warnings.isNotEmpty) cap(FlowCap.warning, AppThemeMode.steady);
    if (body.checkInCap) cap(FlowCap.checkInLow, AppThemeMode.steady);
    if (body.aboveNeck) cap(FlowCap.aboveNeck, AppThemeMode.steady);
    if (balance.spike) cap(FlowCap.loadSpike, AppThemeMode.steady);
    if (!foodRecent) cap(FlowCap.noFood, AppThemeMode.steady);
    if (confidence != FlowConfidence.high) {
      cap(FlowCap.lowConfidence, AppThemeMode.steady);
    }
    if (_isFirstDay(inputs)) cap(FlowCap.firstDay, AppThemeMode.steady);
    if (_isBackFromBreak(inputs)) {
      cap(FlowCap.backFromBreak, AppThemeMode.steady);
    }

    if (hardStop) {
      if (state != AppThemeMode.restore) caps.add(FlowCap.hardStop);
      state = AppThemeMode.restore;
    } else if (state == AppThemeMode.restore && _restoreStreak(inputs)) {
      state = AppThemeMode.steady;
      caps.add(FlowCap.restoreStreak);
    }

    final wake = inputs.wakeState;
    if (wake != null &&
        FlowwRules.rankOf(state) > FlowwRules.rankOf(wake) + 1) {
      state = FlowwRules.raisedOnce(wake);
      caps.add(FlowCap.riseLimit);
    }

    return FlowwDay(
      score: score,
      state: state,
      confidence: confidence,
      body: body,
      fuel: fuel,
      balance: balance,
      strain: strain,
      caps: caps,
      drivers: _driversOf(
        body: body,
        fuel: fuel,
        balance: balance,
        strain: strain,
        hardStop: hardStop,
        noFood: !foodRecent,
      ),
      hardStop: hardStop,
      seeDoctor: seeDoctor,
      learningDay: learningDay,
    );
  }

  FlowConfidence _confidenceOf(FlowwInputs inputs, BodyReading body) {
    if (body.source == BodySource.performance) return FlowConfidence.low;
    final bodyData =
        body.source == BodySource.wearable || body.source == BodySource.checkIn;
    final food = FuelPillar.foodRecent(inputs);
    final load = _hasLoadHistory(inputs);
    final count = [bodyData, food, load].where((value) => value).length;
    if (count == 3) return FlowConfidence.high;
    if (count == 2) return FlowConfidence.medium;
    return FlowConfidence.low;
  }

  bool _hasLoadHistory(FlowwInputs inputs) {
    final from = AppDateUtils.addDays(
      inputs.today,
      -FlowwRules.loadHistoryDays,
    );
    bool recent(DateTime date) {
      final day = AppDateUtils.dateOnly(date);
      return !day.isBefore(from) && !day.isAfter(inputs.today);
    }

    return inputs.sessions.any((session) => recent(session.date)) ||
        inputs.health.any((log) => recent(log.date) && log.hasData);
  }

  int? _learningDayOf(FlowwInputs inputs) {
    DateTime? first;
    for (final log in inputs.health) {
      if (!log.hasRecoverySignal) continue;
      final day = AppDateUtils.dateOnly(log.date);
      if (first == null || day.isBefore(first)) first = day;
    }
    final start = first ?? inputs.memberSince;
    if (start == null) return null;
    final day = AppDateUtils.daysBetween(start, inputs.today) + 1;
    if (day > FlowwRules.learningDays) return null;
    return day.clamp(1, FlowwRules.learningDays);
  }

  bool _isFirstDay(FlowwInputs inputs) {
    final since = inputs.memberSince;
    if (since == null) return false;
    return AppDateUtils.daysBetween(since, inputs.today) <= 0;
  }

  bool _isBackFromBreak(FlowwInputs inputs) {
    DateTime? last;
    for (final session in inputs.sessions) {
      final day = AppDateUtils.dateOnly(session.date);
      if (!day.isBefore(inputs.today)) return false;
      if (last == null || day.isAfter(last)) last = day;
    }
    if (last == null) return false;
    return AppDateUtils.daysBetween(last, inputs.today) >= FlowwRules.breakDays;
  }

  bool _restoreStreak(FlowwInputs inputs) {
    final recent = inputs.recentStates
        .take(FlowwRules.restoreStreakDays)
        .toList();
    return recent.length == FlowwRules.restoreStreakDays &&
        recent.every((state) => state == AppThemeMode.restore);
  }

  List<FlowDriver> _driversOf({
    required BodyReading body,
    required FuelReading fuel,
    required BalanceReading balance,
    required StrainReading strain,
    required bool hardStop,
    required bool noFood,
  }) {
    final drivers = <FlowDriver>[];
    void add(FlowDriverKind kind, double cost) {
      if (cost > 0) drivers.add(FlowDriver(kind, cost));
    }

    double bodyCost(int? points, double share, BodySignal signal) {
      if (points == null) return 0;
      final warning = body.warnings.contains(signal) ? _blockingCost : 0;
      return FlowwRules.bodyWeight * share * (100 - points) + warning;
    }

    if (hardStop && body.illness) {
      add(FlowDriverKind.hardStop, _blockingCost * 2);
    }
    if (body.aboveNeck) add(FlowDriverKind.illness, _capCost);
    add(
      FlowDriverKind.hrv,
      bodyCost(body.hrv, FlowwRules.hrvWeight, BodySignal.hrv),
    );
    add(
      FlowDriverKind.sleep,
      body.source == BodySource.checkIn &&
              body.warnings.contains(BodySignal.sleep)
          ? _blockingCost
          : bodyCost(body.sleep, FlowwRules.sleepWeight, BodySignal.sleep),
    );
    add(
      FlowDriverKind.restingHeartRate,
      bodyCost(
        body.restingHeartRate,
        FlowwRules.restingHeartRateWeight,
        BodySignal.restingHeartRate,
      ),
    );
    if (body.source == BodySource.checkIn && body.score != null) {
      add(FlowDriverKind.checkIn, FlowwRules.bodyWeight * (100 - body.score!));
    }
    add(
      FlowDriverKind.checkIn,
      body.checkInPenalty * FlowwRules.bodyWeight +
          (body.checkInCap ? _capCost : 0),
    );
    if (fuel.score != null) {
      add(
        FlowDriverKind.protein,
        FlowwRules.fuelWeight * FlowwRules.proteinWeight * (100 - fuel.protein),
      );
      add(
        FlowDriverKind.calories,
        FlowwRules.fuelWeight *
            FlowwRules.caloriesWeight *
            (100 - fuel.calories),
      );
      add(
        FlowDriverKind.water,
        FlowwRules.fuelWeight * FlowwRules.waterWeight * (100 - fuel.water),
      );
      final quality = fuel.mealQuality;
      if (quality != null) {
        add(
          FlowDriverKind.mealQuality,
          FlowwRules.fuelWeight *
              FlowwRules.mealQualityWeight *
              (100 - quality),
        );
      }
    }
    final load = balance.load;
    if (load != null) {
      add(
        FlowDriverKind.load,
        FlowwRules.balanceWeight * FlowwRules.loadWeight * (100 - load) +
            (balance.spike ? _capCost : 0),
      );
    }
    final habits = balance.habits;
    if (habits != null) {
      add(
        FlowDriverKind.habits,
        FlowwRules.balanceWeight * FlowwRules.habitsWeight * (100 - habits),
      );
    }
    add(FlowDriverKind.strain, strain.debit.toDouble());
    if (noFood) add(FlowDriverKind.missingFood, _missingFoodCost);
    if (body.score == null) add(FlowDriverKind.missingBody, _missingBodyCost);

    final merged = <FlowDriverKind, double>{};
    for (final driver in drivers) {
      merged[driver.kind] = (merged[driver.kind] ?? 0) + driver.cost;
    }
    final sorted = [
      for (final entry in merged.entries) FlowDriver(entry.key, entry.value),
    ]..sort((a, b) => b.cost.compareTo(a.cost));
    return sorted;
  }
}
