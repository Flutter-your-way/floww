import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';

class MuscleRecoveryData {
  const MuscleRecoveryData({
    required this.daysSinceLastWorkout,
    required this.inRecoveryCount,
    required this.readyMusclesCount,
    required this.fatiguedMusclesCount,
    required this.statuses,
    this.hasWorkouts = false,
  });

  static const empty = MuscleRecoveryData(
    daysSinceLastWorkout: 0,
    inRecoveryCount: 0,
    readyMusclesCount: 0,
    fatiguedMusclesCount: 0,
    statuses: {},
  );

  final int daysSinceLastWorkout;
  final int inRecoveryCount;
  final int readyMusclesCount;
  final int fatiguedMusclesCount;
  final Map<MuscleGroup, MuscleRecoveryStatus> statuses;
  final bool hasWorkouts;

  int countOf(MuscleRecoveryStatus status) => switch (status) {
    MuscleRecoveryStatus.ready => readyMusclesCount,
    MuscleRecoveryStatus.recovering => inRecoveryCount,
    MuscleRecoveryStatus.fatigued => fatiguedMusclesCount,
  };

  String get headline {
    if (!hasWorkouts) return 'All muscles fresh';
    if (fatiguedMusclesCount > 0) {
      return '$fatiguedMusclesCount '
          '${fatiguedMusclesCount == 1 ? 'muscle' : 'muscles'} fatigued';
    }
    if (inRecoveryCount > 0) return '$inRecoveryCount still recovering';
    return 'Every muscle is ready';
  }

  String get detail {
    if (!hasWorkouts) return 'Log a workout to track recovery';
    return '$readyMusclesCount ready · $inRecoveryCount recovering · '
        '$fatiguedMusclesCount fatigued';
  }
}
