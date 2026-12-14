class LongTermCheckpoints {
  const LongTermCheckpoints._();

  static const int everyWeeks = 4;
  static const int offTrackLimit = 2;

  static int? nextCheckpointWeek({
    required int week,
    required int totalWeeks,
    required Set<int> deloadWeeks,
  }) {
    for (var candidate = week; candidate <= totalWeeks; candidate++) {
      if (deloadWeeks.contains(candidate)) return candidate;
      if (deloadWeeks.isEmpty && candidate % everyWeeks == 0) return candidate;
    }
    return null;
  }

  static String? noteOf({
    required int week,
    required int totalWeeks,
    required Set<int> deloadWeeks,
  }) {
    final next = nextCheckpointWeek(
      week: week,
      totalWeeks: totalWeeks,
      deloadWeeks: deloadWeeks,
    );
    if (next == null) return null;
    final retest = next == totalWeeks ? ' and your level retest' : '';
    return next == week
        ? 'Checkpoint this week$retest: WAVE compares your goal trend at the '
              'end of the deload.'
        : 'Next checkpoint: end of week $next$retest.';
  }

  static bool needsChange(List<bool> onTrackHistory) {
    if (onTrackHistory.length < offTrackLimit) return false;
    return onTrackHistory
        .sublist(onTrackHistory.length - offTrackLimit)
        .every((onTrack) => !onTrack);
  }
}
