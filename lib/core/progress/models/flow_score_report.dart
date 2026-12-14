import 'package:flutter/widgets.dart';

import 'package:floww/core/progress/models/progress_view_data.dart';

enum FlowScorePeriod { week, month, year }

class FlowScoreHighlight {
  const FlowScoreHighlight({required this.score, required this.label});

  final int score;
  final String label;
}

class FlowScorePillar {
  const FlowScorePillar({
    required this.label,
    required this.icon,
    required this.percent,
  });

  final String label;
  final IconData icon;
  final int percent;

  double get fraction => (percent / 100).clamp(0.0, 1.0);
}

class FlowScoreCalendarDay {
  const FlowScoreCalendarDay({
    required this.date,
    required this.dayLabel,
    required this.score,
    required this.isActive,
    required this.isToday,
    required this.isFuture,
    this.workoutPercent = 0,
    this.nutritionPercent = 0,
    this.habitPercent = 0,
    this.recoveryPercent = 0,
    this.bodyPercent,
    this.fuelPercent,
    this.balancePercent,
  });

  final DateTime date;
  final String dayLabel;
  final int score;
  final bool isActive;
  final bool isToday;
  final bool isFuture;
  final int workoutPercent;
  final int nutritionPercent;
  final int habitPercent;
  final int recoveryPercent;
  final int? bodyPercent;
  final int? fuelPercent;
  final int? balancePercent;

  double get fraction => (score / 100).clamp(0.0, 1.0);
}

class FlowScoreEntry {
  const FlowScoreEntry({
    required this.label,
    required this.caption,
    required this.score,
    required this.isActive,
  });

  final String label;
  final String caption;
  final int score;
  final bool isActive;

  double get fraction => (score / 100).clamp(0.0, 1.0);
}

class FlowScoreReport {
  const FlowScoreReport({
    required this.period,
    required this.start,
    required this.end,
    required this.averageScore,
    required this.previousAverage,
    required this.activeDays,
    required this.trackedDays,
    required this.best,
    required this.worst,
    required this.bars,
    required this.calendar,
    required this.workoutPercent,
    required this.nutritionPercent,
    required this.habitPercent,
    required this.recoveryPercent,
    required this.entries,
    this.bodyPercent,
    this.fuelPercent,
    this.balancePercent,
  });

  final FlowScorePeriod period;
  final DateTime start;
  final DateTime end;
  final int averageScore;
  final int previousAverage;
  final int activeDays;
  final int trackedDays;
  final FlowScoreHighlight? best;
  final FlowScoreHighlight? worst;
  final List<ProgressBarPoint> bars;
  final List<FlowScoreCalendarDay?> calendar;
  final int workoutPercent;
  final int nutritionPercent;
  final int habitPercent;
  final int recoveryPercent;
  final List<FlowScoreEntry> entries;
  final int? bodyPercent;
  final int? fuelPercent;
  final int? balancePercent;

  bool get hasScores => activeDays > 0;

  bool get hasPrevious => previousAverage > 0;

  int get delta => averageScore - previousAverage;

  bool get isImproving => delta >= 0;

  double get consistency =>
      trackedDays == 0 ? 0 : (activeDays / trackedDays).clamp(0.0, 1.0);
}
