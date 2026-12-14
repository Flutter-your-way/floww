import 'package:flutter/widgets.dart';

enum GuideSection { intro, home, nutrition, workout, habits, progress }

enum GuideAudience { everyone, premium, free }

enum GuideTargetId {
  homeHealth,
  homeFlowScore,
  homeMode,
  homeWorkout,
  homeRecovery,
  homeHabits,
  homeNutrition,
  homeMetrics,
  nutritionDate,
  nutritionWeekly,
  nutritionCalories,
  nutritionMacros,
  nutritionMicros,
  nutritionMeals,
  workoutType,
  workoutDate,
  workoutTabs,
  workoutShift,
  workoutAgenda,
  workoutToday,
  workoutOverview,
  workoutEmpty,
  workoutLog,
  workoutStart,
  habitsDate,
  habitsScore,
  habitsToday,
  habitsEmpty,
  habitsWeekly,
  habitsAdd,
  progressOverview,
  progressFlowScore,
  progressStrength,
  progressAnalytics,
  progressVolume,
  progressHabits,
  progressRecords,
  progressInsights,
  progressWeight,
}

@immutable
class GuideStep {
  const GuideStep({
    required this.icon,
    required this.title,
    required this.body,
    this.highlights = const [],
    this.targets = const [],
    this.hero = false,
    this.optional = false,
    this.audience = GuideAudience.everyone,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<String> highlights;
  final List<GuideTargetId> targets;
  final bool hero;
  final bool optional;
  final GuideAudience audience;
  final String? action;
}

@immutable
class GuideViewState {
  const GuideViewState({
    required this.flow,
    required this.step,
    required this.index,
    required this.count,
    required this.direction,
    required this.nextLabel,
    required this.skipLabel,
  });

  final GuideFlow flow;
  final GuideStep step;
  final int index;
  final int count;
  final int direction;
  final String nextLabel;
  final String skipLabel;

  bool get isFirst => index == 0;
  bool get isLast => index >= count - 1;
}

@immutable
class GuideFlow {
  const GuideFlow({
    required this.section,
    required this.label,
    required this.steps,
    required this.finishLabel,
    this.host,
  });

  final GuideSection section;
  final String label;
  final List<GuideStep> steps;
  final String finishLabel;
  final GuideSection? host;

  GuideSection get hostSection => host ?? section;
}

@immutable
class GuideTargetEntry {
  const GuideTargetEntry({
    required this.context,
    required this.radius,
    required this.padding,
  });

  final BuildContext context;
  final double radius;
  final double padding;
}
