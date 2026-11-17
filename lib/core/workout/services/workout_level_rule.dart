enum WorkoutLevelVerdict {
  checkPending,
  needsEffortData,
  holdLowReserve,
  ready,
  onTrack,
  buildConsistency,
}

class WorkoutLevelRule {
  WorkoutLevelRule._();

  static const int reportWeeks = 4;
  static const double readyAdherence = 0.8;
  static const double steadyAdherence = 0.6;
  static const double minAverageReserve = 1;

  static WorkoutLevelVerdict verdictOf({
    required int weeksLeft,
    required double adherence,
    required double? averageReserve,
  }) {
    if (weeksLeft > 0) return WorkoutLevelVerdict.checkPending;
    if (adherence >= readyAdherence) {
      if (averageReserve == null) return WorkoutLevelVerdict.needsEffortData;
      if (averageReserve < minAverageReserve) {
        return WorkoutLevelVerdict.holdLowReserve;
      }
      return WorkoutLevelVerdict.ready;
    }
    return adherence >= steadyAdherence
        ? WorkoutLevelVerdict.onTrack
        : WorkoutLevelVerdict.buildConsistency;
  }
}
