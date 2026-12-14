import 'dart:math' as math;

import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';

class BodyPillar {
  const BodyPillar();

  BodyReading of(FlowwInputs inputs) {
    final log = logOn(inputs.health, inputs.today);
    final fresh = log != null && !_isStale(log, inputs.now);
    final signals = fresh
        ? _signalsOn(inputs, inputs.today)
        : const _Signals.none();
    final checkIn = log?.checkIn;
    final illness = checkIn?.illness ?? FlowIllness.none;

    if (signals.hasAny) {
      return _withCheckIn(signals, checkIn, illness);
    }

    if (checkIn != null && checkIn.isFull) {
      return _fromCheckIn(inputs, checkIn, illness);
    }

    final performance = performanceOf(inputs.sessions, inputs.today);
    if (performance != null) {
      return BodyReading(
        score: performance,
        source: BodySource.performance,
        illness: illness == FlowIllness.belowNeck,
        aboveNeck: illness == FlowIllness.aboveNeck,
      );
    }

    return BodyReading(
      illness: illness == FlowIllness.belowNeck,
      aboveNeck: illness == FlowIllness.aboveNeck,
    );
  }

  Set<BodySignal> warningsOn(FlowwInputs inputs, DateTime day) {
    final log = logOn(inputs.health, day);
    if (log == null) return const {};
    final signals = _signalsOn(inputs, day);
    final checkIn = log.checkIn;
    return {
      ...signals.warnings,
      if (!signals.hasAny &&
          checkIn != null &&
          checkIn.sleepHours == FlowCheckIn.minItem)
        BodySignal.sleep,
    };
  }

  static int? performanceOf(List<FlowSessionLoad> sessions, DateTime today) {
    final recent = [
      for (final session in sessions)
        if (!AppDateUtils.dateOnly(session.date).isAfter(today)) session,
    ]..sort((a, b) => b.date.compareTo(a.date));
    final last = recent.take(FlowwRules.performanceSessions).toList();
    if (last.isEmpty) return null;
    final share =
        last.fold<double>(0, (total, session) => total + session.creditShare) /
        last.length;
    final rounded = (share * 100).round() / 100;
    if (rounded >= FlowwRules.performanceFullShare) {
      return FlowwRules.performanceTop;
    }
    if (rounded >= FlowwRules.performanceRepsShare) {
      return FlowwRules.performanceMid;
    }
    return FlowwRules.performanceLow;
  }

  static HealthDayLog? logOn(List<HealthDayLog> health, DateTime day) {
    for (final log in health) {
      if (AppDateUtils.isSameDay(log.date, day)) return log;
    }
    return null;
  }

  static int sleepPointsOf(int minutes, double needHours) {
    if (minutes < FlowwRules.warningSleepMinutes) {
      return FlowwRules.warningPoints;
    }
    final percent = (minutes / (needHours * Duration.minutesPerHour) * 100)
        .round();
    if (percent >= 100) return FlowwRules.bandTop;
    if (percent >= FlowwRules.sleepGoodPercent) return FlowwRules.bandGood;
    if (percent >= FlowwRules.sleepFairPercent) return FlowwRules.bandFair;
    return FlowwRules.bandPoor;
  }

  static int restingPointsOf(int delta) {
    if (delta <= 0) return FlowwRules.bandTop;
    if (delta <= FlowwRules.restingGood) return FlowwRules.bandGood;
    if (delta <= FlowwRules.restingFair) return FlowwRules.bandFair;
    if (delta <= FlowwRules.restingPoor) return FlowwRules.bandPoor;
    return FlowwRules.warningPoints;
  }

  static int hrvPointsOfSd(double under) {
    if (under <= 0) return FlowwRules.bandTop;
    if (under <= FlowwRules.hrvGoodSd) return FlowwRules.bandGood;
    if (under <= FlowwRules.hrvFairSd) return FlowwRules.bandFair;
    if (under <= FlowwRules.hrvPoorSd) return FlowwRules.bandPoor;
    return FlowwRules.warningPoints;
  }

  static int hrvPointsOfPercent(int change) {
    if (change >= FlowwRules.hrvTopPercent) return FlowwRules.bandTop;
    if (change >= FlowwRules.hrvGoodPercent) return FlowwRules.bandGood;
    if (change >= FlowwRules.hrvFairPercent) return FlowwRules.bandFair;
    if (change >= FlowwRules.hrvPoorPercent) return FlowwRules.bandPoor;
    return FlowwRules.warningPoints;
  }

  static int combine(int? hrv, int? sleep, int? resting) {
    var total = 0.0;
    var weight = 0.0;
    void add(int? points, double share) {
      if (points == null) return;
      total += points * share;
      weight += share;
    }

    add(hrv, FlowwRules.hrvWeight);
    add(sleep, FlowwRules.sleepWeight);
    add(resting, FlowwRules.restingHeartRateWeight);
    return weight == 0 ? 0 : (total / weight).round();
  }

  BodyReading _withCheckIn(
    _Signals signals,
    FlowCheckIn? checkIn,
    FlowIllness illness,
  ) {
    var penalty = 0;
    final energy = checkIn?.energy;
    final soreness = checkIn?.soreness;
    if (energy != null && energy <= FlowCheckIn.lowItem) {
      penalty += FlowwRules.checkInEnergyPenalty;
    }
    if (soreness != null && soreness <= FlowCheckIn.lowItem) {
      penalty += FlowwRules.checkInSorenessPenalty;
    }
    final base = combine(signals.hrv, signals.sleep, signals.resting);
    return BodyReading(
      score: math.max(0, base - penalty),
      source: BodySource.wearable,
      hrv: signals.hrv,
      sleep: signals.sleep,
      restingHeartRate: signals.resting,
      warnings: signals.warnings,
      checkInPenalty: penalty,
      checkInCap: checkIn?.hasLowestAnswer ?? false,
      illness: illness == FlowIllness.belowNeck,
      aboveNeck: illness == FlowIllness.aboveNeck,
      hrvChangePercent: signals.hrvChangePercent,
      restingHeartRateDelta: signals.restingDelta,
    );
  }

  BodyReading _fromCheckIn(
    FlowwInputs inputs,
    FlowCheckIn checkIn,
    FlowIllness illness,
  ) {
    final answers = checkIn.answered;
    final average = answers.fold<int>(0, (a, b) => a + b) / answers.length;
    final raw = (average * FlowwRules.checkInScale).round();
    final performance = performanceOf(inputs.sessions, inputs.today);
    final cap = performance == null
        ? FlowwRules.checkInNoSessionCap
        : performance + FlowwRules.checkInSpamMargin;
    return BodyReading(
      score: math.min(raw, cap),
      source: BodySource.checkIn,
      warnings: {
        if (checkIn.sleepHours == FlowCheckIn.minItem) BodySignal.sleep,
      },
      checkInCap: checkIn.hasLowestAnswer,
      illness: illness == FlowIllness.belowNeck,
      aboveNeck: illness == FlowIllness.aboveNeck,
    );
  }

  _Signals _signalsOn(FlowwInputs inputs, DateTime day) {
    final log = logOn(inputs.health, day);
    if (log == null) return const _Signals.none();
    final warnings = <BodySignal>{};

    int? sleep;
    if (log.sleepMinutes > 0) {
      sleep = sleepPointsOf(
        log.sleepMinutes,
        inputs.sleepNeedHours ?? FlowwRules.defaultSleepNeedHours,
      );
      if (sleep == FlowwRules.warningPoints) warnings.add(BodySignal.sleep);
    }

    int? resting;
    int? restingDelta;
    final rhr = log.restingHeartRate ?? 0;
    if (rhr > 0) {
      final prior = [
        for (final entry in _between(
          inputs.health,
          AppDateUtils.addDays(day, -FlowwRules.restingWindowDays),
          AppDateUtils.addDays(day, -1),
        ))
          if ((entry.restingHeartRate ?? 0) > 0) entry.restingHeartRate!,
      ];
      if (prior.length >= FlowwRules.baselineMinValues) {
        final average = prior.reduce((a, b) => a + b) / prior.length;
        restingDelta = (rhr - average).round();
        resting = restingPointsOf(restingDelta);
        if (resting == FlowwRules.warningPoints) {
          warnings.add(BodySignal.restingHeartRate);
        }
      }
    }

    final hrv = _hrvOn(inputs.health, day);
    if (hrv != null && hrv.warning) warnings.add(BodySignal.hrv);

    return _Signals(
      hrv: hrv?.points,
      sleep: sleep,
      resting: resting,
      warnings: warnings,
      hrvChangePercent: hrv?.changePercent,
      restingDelta: restingDelta,
    );
  }

  _HrvRead? _hrvOn(List<HealthDayLog> health, DateTime day) {
    final nights = [
      for (final entry in _between(
        health,
        AppDateUtils.addDays(day, -(FlowwRules.hrvBaselineDays - 1)),
        day,
      ))
        if ((entry.hrvMs ?? 0) > 0) entry,
    ];
    final windowStart = AppDateUtils.addDays(
      day,
      -(FlowwRules.hrvWindowDays - 1),
    );
    final window = [
      for (final night in nights)
        if (!AppDateUtils.dateOnly(night.date).isBefore(windowStart)) night,
    ];
    if (window.length < FlowwRules.hrvMinNights) return null;

    final recentRaw = _mean([for (final night in window) night.hrvMs!]);
    final earlier = [
      for (final night in nights)
        if (AppDateUtils.dateOnly(night.date).isBefore(windowStart))
          night.hrvMs!,
    ];
    final baselineRaw = earlier.length >= FlowwRules.hrvMinNights
        ? _mean(earlier)
        : _mean([for (final night in nights) night.hrvMs!]);
    final changePercent = ((recentRaw / baselineRaw - 1) * 100).round();

    if (nights.length < FlowwRules.hrvSdNights) {
      final points = hrvPointsOfPercent(changePercent);
      return _HrvRead(
        points: points,
        warning: points == FlowwRules.warningPoints,
        changePercent: changePercent,
      );
    }

    final logs = [for (final night in nights) math.log(night.hrvMs!)];
    final mean = _mean(logs);
    final sd = _sd(logs, mean);
    final recent = _mean([for (final night in window) math.log(night.hrvMs!)]);
    final under = sd == 0 ? 0.0 : _round2((mean - recent) / sd);
    var points = hrvPointsOfSd(under);

    final tonight = logOn(health, day)?.hrvMs ?? 0;
    if (tonight > 0 && sd > 0) {
      final nightUnder = _round2((mean - math.log(tonight)) / sd);
      if (nightUnder > FlowwRules.hrvNightWarningSd) {
        points = FlowwRules.warningPoints;
      }
    }

    return _HrvRead(
      points: points,
      warning: points == FlowwRules.warningPoints,
      changePercent: changePercent,
    );
  }

  static bool _isStale(HealthDayLog log, DateTime now) =>
      now.difference(log.syncedAt).inHours > FlowwRules.staleHours;

  static Iterable<HealthDayLog> _between(
    List<HealthDayLog> health,
    DateTime from,
    DateTime to,
  ) => health.where((log) {
    final day = AppDateUtils.dateOnly(log.date);
    return !day.isBefore(AppDateUtils.dateOnly(from)) &&
        !day.isAfter(AppDateUtils.dateOnly(to));
  });

  static double _mean(List<double> values) =>
      values.reduce((a, b) => a + b) / values.length;

  static double _sd(List<double> values, double mean) {
    if (values.length < 2) return 0;
    final variance =
        values.fold<double>(0, (total, v) => total + (v - mean) * (v - mean)) /
        (values.length - 1);
    return math.sqrt(variance);
  }

  static double _round2(double value) => (value * 100).round() / 100;
}

class _Signals {
  const _Signals({
    required this.hrv,
    required this.sleep,
    required this.resting,
    required this.warnings,
    this.hrvChangePercent,
    this.restingDelta,
  });

  const _Signals.none()
    : hrv = null,
      sleep = null,
      resting = null,
      warnings = const {},
      hrvChangePercent = null,
      restingDelta = null;

  final int? hrv;
  final int? sleep;
  final int? resting;
  final Set<BodySignal> warnings;
  final int? hrvChangePercent;
  final int? restingDelta;

  bool get hasAny => hrv != null || sleep != null || resting != null;
}

class _HrvRead {
  const _HrvRead({
    required this.points,
    required this.warning,
    required this.changePercent,
  });

  final int points;
  final bool warning;
  final int changePercent;
}
