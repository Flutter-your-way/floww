import 'package:flutter/widgets.dart';

import 'package:floww/config/entities/daily_flow_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';
import 'package:floww/core/recovery/models/muscle_recovery_data.dart';
import 'package:floww/config/constants/app_icons.dart';

enum FlowScoreBoostKind { checkIn, workout, habits, nutrition, water, sleep }

class FlowScoreBoost {
  const FlowScoreBoost({
    required this.kind,
    required this.label,
    required this.points,
    required this.completed,
  });

  final FlowScoreBoostKind kind;
  final String label;
  final int points;
  final bool completed;
}

class FlowScoreComponent {
  const FlowScoreComponent({
    required this.icon,
    required this.title,
    required this.detail,
    required this.points,
    required this.maxPoints,
    required this.hintPoints,
    required this.hint,
    this.score,
  });

  final IconData icon;
  final String title;
  final String detail;
  final int? score;
  final int points;
  final int maxPoints;
  final int hintPoints;
  final String hint;

  bool get isComplete => points >= maxPoints;

  double get fraction => maxPoints == 0 ? 0 : points / maxPoints;
}

class FlowScoreBreakdown {
  const FlowScoreBreakdown({
    required this.weeklyAveragePercent,
    required this.components,
    this.todayPercent = 0,
    this.strainDebit = 0,
  });

  static const empty = FlowScoreBreakdown(
    weeklyAveragePercent: 0,
    components: [],
  );

  final int weeklyAveragePercent;
  final List<FlowScoreComponent> components;
  final int todayPercent;
  final int strainDebit;

  int get pointsLeftPercent => 100 - todayPercent;
}

class FlowModeDetail {
  const FlowModeDetail({
    required this.mode,
    required this.statusLabel,
    required this.reasons,
    required this.tips,
  });

  final AppThemeMode mode;
  final String statusLabel;
  final List<String> reasons;
  final List<String> tips;

  static const empty = FlowModeDetail(
    mode: AppThemeMode.restore,
    statusLabel: 'Active today · Set by WAVE AI',
    reasons: [],
    tips: [],
  );
}

enum RecoveryMetricAccent { sleep, hrv, energy }

class RecoveryMetric {
  const RecoveryMetric({
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.percent,
    required this.accent,
    this.hasData = true,
  });

  factory RecoveryMetric.missing(RecoveryMetricAccent accent) => RecoveryMetric(
    icon: switch (accent) {
      RecoveryMetricAccent.sleep => AppIcons.sleep,
      RecoveryMetricAccent.hrv => AppIcons.hrv,
      RecoveryMetricAccent.energy => AppIcons.bolt,
    },
    label: switch (accent) {
      RecoveryMetricAccent.sleep => 'Sleep',
      RecoveryMetricAccent.hrv => 'HRV',
      RecoveryMetricAccent.energy => 'Energy',
    },
    valueLabel: 'No data',
    percent: 0,
    accent: accent,
    hasData: false,
  );

  final IconData icon;
  final String label;
  final String valueLabel;
  final int percent;
  final RecoveryMetricAccent accent;
  final bool hasData;
}

class RecoveryDetail {
  const RecoveryDetail({
    required this.percent,
    required this.levelLabel,
    required this.metrics,
  });

  static const empty = RecoveryDetail(
    percent: 0,
    levelLabel: 'Unknown',
    metrics: [],
  );

  final int percent;
  final String levelLabel;
  final List<RecoveryMetric> metrics;

  bool get hasData => metrics.isNotEmpty;

  List<RecoveryMetric> get displayMetrics => [
    for (final accent in RecoveryMetricAccent.values)
      metrics.firstWhere(
        (metric) => metric.accent == accent,
        orElse: () => RecoveryMetric.missing(accent),
      ),
  ];
}

class HabitItem {
  const HabitItem({
    required this.id,
    required this.title,
    required this.valueLabel,
    required this.completed,
  });

  final String id;
  final String title;
  final String valueLabel;
  final bool completed;
}

class WorkoutRecommendation {
  const WorkoutRecommendation({
    required this.title,
    required this.durationLabel,
    required this.intensityLabel,
    required this.reasons,
    this.intensityLevel = 0,
    this.imageUrl,
    this.active,
    this.catchUpFrom,
    this.eyebrowLabel = "TODAY'S WORKOUT",
    this.actionLabel = 'START WORKOUT',
  });

  final String title;
  final String durationLabel;
  final String intensityLabel;
  final int intensityLevel;
  final List<String> reasons;
  final String? imageUrl;
  final ActiveWorkoutSummary? active;
  final DateTime? catchUpFrom;
  final String eyebrowLabel;
  final String actionLabel;

  bool get isActive => active != null;

  bool get isCatchUp => catchUpFrom != null;
}

class RestDaySummary {
  const RestDaySummary({
    required this.message,
    this.actionLabel = 'TRAIN ANYWAY',
  });

  final String message;
  final String actionLabel;
}

class ActiveWorkoutSummary {
  const ActiveWorkoutSummary({
    required this.statusLabel,
    required this.isPaused,
    required this.positionLabel,
    required this.progress,
    required this.progressLabel,
    required this.percentLabel,
    this.nextTitle,
    this.nextDetail,
  });

  final String statusLabel;
  final bool isPaused;
  final String positionLabel;
  final double progress;
  final String progressLabel;
  final String percentLabel;
  final String? nextTitle;
  final String? nextDetail;
}

class CompletedWorkoutStat {
  const CompletedWorkoutStat({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;
}

class CompletedWorkoutExercise {
  const CompletedWorkoutExercise({required this.name, required this.setsLabel});

  final String name;
  final String setsLabel;
}

class CompletedWorkout {
  const CompletedWorkout({
    required this.sessionId,
    required this.title,
    required this.completedLabel,
    required this.stats,
    required this.highlights,
    this.exercises = const [],
    this.imageUrl,
  });

  final String sessionId;
  final String title;
  final String completedLabel;
  final List<CompletedWorkoutStat> stats;
  final List<String> highlights;
  final List<CompletedWorkoutExercise> exercises;
  final String? imageUrl;
}

class NutritionSummary {
  const NutritionSummary({
    required this.totalCalories,
    required this.calorieGoal,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.proteinGoalG = 0,
    this.carbsGoalG = 0,
    this.fatsGoalG = 0,
  });

  final int totalCalories;
  final int calorieGoal;
  final int proteinG;
  final int carbsG;
  final int fatsG;
  final int proteinGoalG;
  final int carbsGoalG;
  final int fatsGoalG;

  List<double> get macroFractions => [
    _fractionOf(proteinG, proteinGoalG),
    _fractionOf(carbsG, carbsGoalG),
    _fractionOf(fatsG, fatsGoalG),
  ];

  static double _fractionOf(int value, int goal) =>
      goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0);
}

class ProgressItem {
  const ProgressItem({
    required this.label,
    required this.fraction,
    required this.isComplete,
  });

  final String label;
  final String fraction;
  final bool isComplete;
}

class TodayProgress {
  const TodayProgress({
    required this.completedCount,
    required this.totalCount,
    required this.items,
  });

  static const empty = TodayProgress(
    completedCount: 0,
    totalCount: 0,
    items: [],
  );

  final int completedCount;
  final int totalCount;
  final List<ProgressItem> items;

  int get percent =>
      totalCount == 0 ? 0 : ((completedCount / totalCount) * 100).round();
}

class HomeSnapshot {
  const HomeSnapshot({
    required this.userName,
    required this.streakCount,
    required this.flowScorePercent,
    required this.displayFlowScorePercent,
    this.modeReason = FlowModeReason.score,
    this.floww = FlowwDay.empty,
    this.startingPoint,
    required this.flowScoreBreakdown,
    required this.flowScoreBoosts,
    required this.recovery,
    required this.flowMode,
    required this.habits,
    required this.workout,
    required this.completedWorkout,
    this.restDay,
    this.needsProgram = false,
    this.hasTrainedBefore = false,
    required this.nutrition,
    required this.todayProgress,
    required this.muscleRecovery,
    required this.waveInsight,
    required this.todayFlowEntry,
  });

  static const empty = HomeSnapshot(
    userName: '',
    streakCount: 0,
    flowScorePercent: 0,
    displayFlowScorePercent: 0,
    flowScoreBreakdown: FlowScoreBreakdown.empty,
    flowScoreBoosts: [],
    recovery: RecoveryDetail.empty,
    flowMode: FlowModeDetail.empty,
    habits: [],
    workout: null,
    completedWorkout: null,
    nutrition: NutritionSummary(
      totalCalories: 0,
      calorieGoal: 0,
      proteinG: 0,
      carbsG: 0,
      fatsG: 0,
    ),
    todayProgress: TodayProgress.empty,
    muscleRecovery: MuscleRecoveryData.empty,
    waveInsight: null,
    todayFlowEntry: null,
  );

  final String userName;
  final int streakCount;
  final int flowScorePercent;
  final int displayFlowScorePercent;
  final FlowModeReason modeReason;
  final FlowwDay floww;
  final int? startingPoint;
  final FlowScoreBreakdown flowScoreBreakdown;
  final List<FlowScoreBoost> flowScoreBoosts;
  final RecoveryDetail recovery;
  final FlowModeDetail flowMode;
  final List<HabitItem> habits;
  final WorkoutRecommendation? workout;
  final CompletedWorkout? completedWorkout;
  final RestDaySummary? restDay;
  final bool needsProgram;
  final bool hasTrainedBefore;
  final NutritionSummary nutrition;
  final TodayProgress todayProgress;
  final MuscleRecoveryData muscleRecovery;
  final String? waveInsight;
  final DailyFlowEntry? todayFlowEntry;

  HomeSnapshot withHabits(List<HabitItem> habits) => HomeSnapshot(
    userName: userName,
    streakCount: streakCount,
    flowScorePercent: flowScorePercent,
    displayFlowScorePercent: displayFlowScorePercent,
    modeReason: modeReason,
    floww: floww,
    startingPoint: startingPoint,
    flowScoreBreakdown: flowScoreBreakdown,
    flowScoreBoosts: flowScoreBoosts,
    recovery: recovery,
    flowMode: flowMode,
    habits: habits,
    workout: workout,
    completedWorkout: completedWorkout,
    restDay: restDay,
    needsProgram: needsProgram,
    hasTrainedBefore: hasTrainedBefore,
    nutrition: nutrition,
    todayProgress: todayProgress,
    muscleRecovery: muscleRecovery,
    waveInsight: waveInsight,
    todayFlowEntry: todayFlowEntry,
  );
}
