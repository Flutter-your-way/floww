import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/flow_score/models/flow_check_in.dart';

class HealthDayLog {
  const HealthDayLog({
    required this.date,
    required this.steps,
    required this.activeCaloriesKcal,
    required this.sleepMinutes,
    required this.workoutCount,
    required this.syncedAt,
    this.restingHeartRate,
    this.hrvMs,
    this.workoutMinutes = 0,
    this.workoutTrimp,
    this.checkIn,
  });

  factory HealthDayLog.fromJson(Map<String, dynamic> json) => HealthDayLog(
    date: DateTime.parse(json['date'] as String),
    steps: (json['steps'] as num? ?? 0).toInt(),
    activeCaloriesKcal: (json['activeCaloriesKcal'] as num? ?? 0).toInt(),
    sleepMinutes: (json['sleepMinutes'] as num? ?? 0).toInt(),
    workoutCount: (json['workoutCount'] as num? ?? 0).toInt(),
    syncedAt: DateTime.parse(json['syncedAt'] as String).toLocal(),
    restingHeartRate: (json['restingHeartRate'] as num?)?.toInt(),
    hrvMs: (json['hrvMs'] as num?)?.toDouble(),
    workoutMinutes: (json['workoutMinutes'] as num? ?? 0).toInt(),
    workoutTrimp: (json['workoutTrimp'] as num?)?.toDouble(),
    checkIn: json['checkIn'] is Map
        ? FlowCheckIn.fromJson(
            Map<String, dynamic>.from(json['checkIn'] as Map),
          )
        : null,
  );

  final DateTime date;
  final int steps;
  final int activeCaloriesKcal;
  final int sleepMinutes;
  final int workoutCount;
  final DateTime syncedAt;
  final int? restingHeartRate;
  final double? hrvMs;
  final int workoutMinutes;
  final double? workoutTrimp;
  final FlowCheckIn? checkIn;

  bool get hasRecoverySignal =>
      sleepMinutes > 0 || (hrvMs ?? 0) > 0 || (restingHeartRate ?? 0) > 0;

  bool get hasData =>
      steps > 0 ||
      activeCaloriesKcal > 0 ||
      sleepMinutes > 0 ||
      workoutCount > 0 ||
      restingHeartRate != null ||
      hrvMs != null;

  Map<String, dynamic> toJson() => {
    'date': AppDateUtils.dateKey(date),
    'steps': steps,
    'activeCaloriesKcal': activeCaloriesKcal,
    'sleepMinutes': sleepMinutes,
    'workoutCount': workoutCount,
    'workoutMinutes': workoutMinutes,
    'syncedAt': AppDateUtils.isoKey(syncedAt),
    if (restingHeartRate != null) 'restingHeartRate': restingHeartRate,
    if (hrvMs != null) 'hrvMs': hrvMs,
    if (workoutTrimp != null) 'workoutTrimp': workoutTrimp,
  };
}
