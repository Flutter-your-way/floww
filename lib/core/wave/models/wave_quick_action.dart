import 'package:flutter/material.dart';
import 'package:floww/config/constants/app_icons.dart';

enum WaveQuickAction {
  todayPlan,
  shoulderPain,
  finishedWorkout,
  logMeal,
  scoreBreakdown;

  String get label => switch (this) {
    WaveQuickAction.todayPlan => 'What should I do today?',
    WaveQuickAction.shoulderPain => 'My shoulder hurts',
    WaveQuickAction.finishedWorkout => 'I just finished my workout',
    WaveQuickAction.logMeal => 'Log my meal',
    WaveQuickAction.scoreBreakdown => 'Why is my score low?',
  };

  IconData get icon => switch (this) {
    WaveQuickAction.todayPlan => AppIcons.bolt,
    WaveQuickAction.shoulderPain => AppIcons.hrRecovery,
    WaveQuickAction.finishedWorkout => AppIcons.heartRate,
    WaveQuickAction.logMeal => AppIcons.meal,
    WaveQuickAction.scoreBreakdown => AppIcons.trendUp,
  };

  List<String> get keywords => switch (this) {
    WaveQuickAction.todayPlan => const ['today', 'plan', 'what should'],
    WaveQuickAction.shoulderPain => const [
      'shoulder',
      'hurt',
      'pain',
      'injury',
    ],
    WaveQuickAction.finishedWorkout => const [
      'finished',
      'done',
      'completed workout',
    ],
    WaveQuickAction.logMeal => const ['log my meal', 'log meal', 'ate', 'food'],
    WaveQuickAction.scoreBreakdown => const [
      'score',
      'flow score',
      'why is my',
    ],
  };
}
