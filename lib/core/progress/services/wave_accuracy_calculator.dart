import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/entities/workout_session_log_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/progress/models/wave_accuracy.dart';
import 'package:floww/core/workout/models/session_rating.dart';
import 'package:floww/core/workout/services/training_rules.dart';

class WaveAccuracyCalculator {
  const WaveAccuracyCalculator();

  static const int painFlag = 3;
  static const int underTargetGap = 2;

  static int targetEffortOf(AppThemeMode state) =>
      TrainingRules.targetEffortOf(state);

  WaveAccuracy weekOf({
    required List<WorkoutSessionLog> sessions,
    required Map<String, DailyFlowEntry> flowDays,
    required DateTime weekStart,
  }) {
    final weekEnd = AppDateUtils.addDays(weekStart, 7);
    var overall = AccuracyTally.empty;
    final byState = <AppThemeMode, AccuracyTally>{};
    for (final session in sessions) {
      if (session.date.isBefore(weekStart) || !session.date.isBefore(weekEnd)) {
        continue;
      }
      final state = session.state;
      if (state == null) continue;
      final verdict = verdictOf(session, state, flowDays);
      if (verdict == DayVerdict.unsure) continue;
      overall = overall.add(verdict);
      byState[state] = (byState[state] ?? AccuracyTally.empty).add(verdict);
    }
    return WaveAccuracy(overall: overall, byState: byState);
  }

  DayVerdict verdictOf(
    WorkoutSessionLog session,
    AppThemeMode state,
    Map<String, DailyFlowEntry> flowDays,
  ) {
    final rating = session.rating;
    return switch (state) {
      AppThemeMode.flow => _flowVerdict(session, rating),
      AppThemeMode.steady => _steadyVerdict(session, rating),
      AppThemeMode.restore => _restoreVerdict(session, rating, flowDays),
    };
  }

  DayVerdict _flowVerdict(WorkoutSessionLog session, SessionRating? rating) {
    if (rating == null) return DayVerdict.unsure;
    final stoppedEarly = session.status == WorkoutSessionStatus.abandoned;
    if (rating == SessionRating.tooHard ||
        stoppedEarly ||
        session.peakPain >= painFlag) {
      return DayVerdict.wrong;
    }
    if (rating != SessionRating.right) return DayVerdict.unsure;
    final rpe = session.rpe;
    return rpe != null && rpe > targetEffortOf(AppThemeMode.flow)
        ? DayVerdict.wrong
        : DayVerdict.right;
  }

  DayVerdict _steadyVerdict(WorkoutSessionLog session, SessionRating? rating) {
    final rpe = session.rpe;
    return switch (rating) {
      SessionRating.right => DayVerdict.right,
      SessionRating.tooHard => DayVerdict.wrong,
      SessionRating.tooEasy
          when rpe != null &&
              targetEffortOf(AppThemeMode.steady) - rpe >= underTargetGap =>
        DayVerdict.wrong,
      _ => DayVerdict.unsure,
    };
  }

  DayVerdict _restoreVerdict(
    WorkoutSessionLog session,
    SessionRating? rating,
    Map<String, DailyFlowEntry> flowDays,
  ) {
    if (rating == SessionRating.neededIt) return DayVerdict.right;
    if (rating != SessionRating.feltFine) return DayVerdict.unsure;
    final nextMorning =
        flowDays[AppDateUtils.dateKey(AppDateUtils.addDays(session.date, 1))];
    final body = nextMorning?.body;
    if (body == null) return DayVerdict.unsure;
    return FlowwRules.recoveryBandOf(body) == RecoveryBand.high
        ? DayVerdict.wrong
        : DayVerdict.right;
  }
}
