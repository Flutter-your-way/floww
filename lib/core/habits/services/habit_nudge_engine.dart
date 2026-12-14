import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/habits/models/habit_definition.dart';
import 'package:floww/core/habits/models/habit_nudge.dart';
import 'package:floww/core/habits/services/habit_snapshot_builder.dart';

class HabitNudgeEngine {
  HabitNudgeEngine._();

  static const List<int> milestones = [3, 7, 14, 30, 60, 90];
  static const int minProtectedStreak = 2;
  static const int relapseWindowDays = 30;

  static bool isMilestone(int days) => milestones.contains(days);

  static int? nextMilestone(int days) =>
      milestones.where((milestone) => milestone > days).firstOrNull;

  static List<HabitNudge> detect(HabitSnapshot snapshot, {String? habitId}) {
    final today = snapshot.today;
    final nudges = <HabitNudge>[
      for (final definition in snapshot.activeDefinitions)
        if ((habitId == null || definition.id == habitId) &&
            definition.activeOn(today))
          ?_nudgeOf(snapshot, definition, today),
    ];
    nudges.sort((a, b) {
      final byKind = a.kind.index.compareTo(b.kind.index);
      if (byKind != 0) return byKind;
      return b.streakDays.compareTo(a.streakDays);
    });
    return nudges;
  }

  static HabitNudge? _nudgeOf(
    HabitSnapshot snapshot,
    HabitDefinition definition,
    DateTime today,
  ) {
    if (definition.isQuit) return _quitNudgeOf(snapshot, definition, today);

    final state = snapshot.streakStateOf(definition.id);
    if (state.isDoneToday && isMilestone(state.currentDays)) {
      return _nudge(
        HabitNudgeKind.milestone,
        definition,
        today,
        streakDays: state.currentDays,
      );
    }
    if (state.isDoneToday || !state.isDueToday) return null;
    if (state.missedLastDueDay) {
      return _nudge(
        HabitNudgeKind.comeback,
        definition,
        today,
        streakDays: 0,
        previousStreakDays: state.lostStreakDays,
        missedDays: state.missedDays,
      );
    }
    if (state.daysBeforeToday >= minProtectedStreak) {
      return _nudge(
        HabitNudgeKind.protection,
        definition,
        today,
        streakDays: state.daysBeforeToday,
      );
    }
    return null;
  }

  static HabitNudge? _quitNudgeOf(
    HabitSnapshot snapshot,
    HabitDefinition definition,
    DateTime today,
  ) {
    final quit = snapshot.quitProgressOf(definition.id);
    if (quit == null) return null;
    final lastSlip = quit.lastSlip;
    if (lastSlip != null && AppDateUtils.isSameDay(lastSlip, today)) {
      return _nudge(
        HabitNudgeKind.relapse,
        definition,
        today,
        streakDays: 0,
        previousStreakDays: quit.previousCleanDays ?? 0,
        recentSlips: quit.slipsSince(
          AppDateUtils.addDays(today, -relapseWindowDays + 1),
        ),
      );
    }
    if (isMilestone(quit.currentCleanDays)) {
      return _nudge(
        HabitNudgeKind.milestone,
        definition,
        today,
        streakDays: quit.currentCleanDays,
        previousStreakDays: quit.previousCleanDays ?? 0,
      );
    }
    return null;
  }

  static HabitNudge _nudge(
    HabitNudgeKind kind,
    HabitDefinition definition,
    DateTime today, {
    required int streakDays,
    int previousStreakDays = 0,
    int missedDays = 0,
    int recentSlips = 0,
  }) => HabitNudge(
    kind: kind,
    habitId: definition.id,
    habitTitle: definition.title,
    date: today,
    streakDays: streakDays,
    previousStreakDays: previousStreakDays,
    missedDays: missedDays,
    recentSlips: recentSlips,
    isQuit: definition.isQuit,
  );
}
