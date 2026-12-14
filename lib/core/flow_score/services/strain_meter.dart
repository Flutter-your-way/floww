import 'dart:math' as math;

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/flow_score/models/floww_inputs.dart';
import 'package:floww/core/flow_score/services/body_pillar.dart';

class StrainMeter {
  const StrainMeter();

  static const int defaultPlannedMinutes = 45;

  StrainReading of(FlowwInputs inputs) {
    final log = BodyPillar.logOn(inputs.health, inputs.today);
    final fresh =
        log != null &&
        inputs.now.difference(log.syncedAt).inHours <= FlowwRules.staleHours;

    var sessionMinutes = 0.0;
    for (final session in inputs.sessions) {
      if (AppDateUtils.isSameDay(session.date, inputs.today)) {
        sessionMinutes += session.minutes;
      }
    }
    final wearable = fresh ? log.workoutMinutes : 0;
    final unplanned = math.max(0.0, wearable - sessionMinutes);

    var debit = 0;
    double? ratio;
    if (unplanned > 0 && log != null) {
      final trimp = log.workoutTrimp ?? 0;
      final raw = trimp > 0 && wearable > 0
          ? trimp * unplanned / wearable / plannedTrimpOf(inputs)
          : unplanned * FlowwRules.defaultEffort / plannedLoadOf(inputs);
      ratio = (raw * 100).round() / 100;
      debit = debitOf(ratio);
    }

    final outside = log?.checkIn?.outsideActivity;
    if (outside == FlowOutsideActivity.fullSession) {
      debit = FlowwRules.trainingDoneDebit;
    } else if (outside == FlowOutsideActivity.some) {
      debit = math.max(debit, FlowwRules.strainLightDebit);
    }

    return StrainReading(
      ratio: ratio,
      debit: debit,
      unplannedMinutes: unplanned.round(),
    );
  }

  static List<FlowSessionLoad> _recentOf(FlowwInputs inputs) {
    final previous = [
      for (final session in inputs.sessions)
        if (AppDateUtils.dateOnly(session.date).isBefore(inputs.today)) session,
    ]..sort((a, b) => b.date.compareTo(a.date));
    return previous.take(FlowwRules.plannedSessions).toList();
  }

  static double plannedLoadOf(FlowwInputs inputs) {
    final recent = _recentOf(inputs);
    if (recent.isNotEmpty) {
      final load =
          recent.fold<double>(0, (total, s) => total + s.load) / recent.length;
      if (load > 0) return load;
    }
    final planned = inputs.plannedMinutes ?? defaultPlannedMinutes;
    return math.max(1, planned) * FlowwRules.defaultEffort.toDouble();
  }

  static double plannedTrimpOf(FlowwInputs inputs) {
    final recent = _recentOf(inputs);
    if (recent.isNotEmpty) {
      final minutes =
          recent.fold<double>(0, (total, s) => total + s.minutes) /
          recent.length;
      if (minutes > 0) return minutes * FlowwRules.trimpPerMinute;
    }
    final planned = inputs.plannedMinutes ?? defaultPlannedMinutes;
    return math.max(1, planned) * FlowwRules.trimpPerMinute.toDouble();
  }

  static int debitOf(double ratio) {
    if (ratio < FlowwRules.strainLight) return 0;
    if (ratio < FlowwRules.strainMid) return FlowwRules.strainLightDebit;
    if (ratio <= FlowwRules.strainHeavy) return FlowwRules.strainMidDebit;
    return FlowwRules.trainingDoneDebit;
  }
}
