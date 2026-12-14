import 'package:floww/core/habits/models/habit_nudge.dart';

class HabitNudgeLines {
  HabitNudgeLines._();

  static String label(HabitNudge nudge) => switch (nudge.kind) {
    HabitNudgeKind.milestone => 'MILESTONE',
    HabitNudgeKind.relapse => 'FRESH START',
    HabitNudgeKind.comeback => 'BACK ON TRACK',
    HabitNudgeKind.protection => 'STREAK PROTECTION',
  };

  static String title(HabitNudge nudge) => switch (nudge.kind) {
    HabitNudgeKind.milestone =>
      nudge.isQuit
          ? '${_days(nudge.streakDays)} free of ${nudge.habitTitle}'
          : '${_days(nudge.streakDays)} of ${nudge.habitTitle}',
    HabitNudgeKind.relapse => 'Today resets the count, not your progress',
    HabitNudgeKind.comeback => 'Pick ${nudge.habitTitle} back up today',
    HabitNudgeKind.protection =>
      'Keep your ${nudge.streakDays}-day ${nudge.habitTitle} streak going',
  };

  static String message(HabitNudge nudge) {
    final options = switch (nudge.kind) {
      HabitNudgeKind.milestone => _milestoneLines(nudge),
      HabitNudgeKind.relapse => _relapseLines(nudge),
      HabitNudgeKind.comeback => _comebackLines(nudge),
      HabitNudgeKind.protection => _protectionLines(nudge),
    };
    return options[_pick(nudge.key, options.length)];
  }

  static List<String> _milestoneLines(HabitNudge nudge) {
    final specific = switch (nudge.streakDays) {
      3 =>
        'Three days in a row. The hardest part of any habit is starting, '
            'and you are past it.',
      7 =>
        'A full week without a gap. This is where a routine starts to '
            'feel like part of your day.',
      14 =>
        'Two weeks straight. Your consistency is now doing more work '
            'than your willpower.',
      30 => 'Thirty days. That is a real habit now, built one day at a time.',
      60 =>
        'Sixty days of showing up. Very few people get this far, and '
            'you did it quietly and steadily.',
      90 =>
        'Ninety days. This is who you are now, not something you are '
            'trying out.',
      _ =>
        'That is ${_days(nudge.streakDays)} in a row. Steady work like '
            'this is what lasts.',
    };
    return [
      specific,
      if (nudge.isQuit && nudge.previousStreakDays > 0)
        'You have now gone ${_days(nudge.streakDays)} since your last slip. '
            'Every fresh start you made led here.',
    ];
  }

  static List<String> _relapseLines(HabitNudge nudge) {
    final previous = nudge.previousStreakDays;
    return [
      if (previous > 0)
        'You stayed clear for ${_days(previous)} before today, and those '
            'days still count. Tomorrow is day one of your next run.',
      if (previous > 0)
        'One slip does not erase ${_days(previous)} of effort. Note what '
            'led to it, then start fresh tomorrow.',
      'Logging it honestly is the hard part, and you did it. Tomorrow is '
          'a clean start.',
      'Setbacks are part of quitting anything. What matters is the next '
          'choice, and you get to make it fresh tomorrow.',
    ];
  }

  static List<String> _comebackLines(HabitNudge nudge) {
    final lost = nudge.previousStreakDays;
    return [
      if (lost >= 2)
        'Your ${_days(lost)} run paused, but those days still built the '
            'habit. One check in today starts the next one.',
      if (nudge.missedDays > 1)
        'It has been a few days, and that is fine. Start small today and '
            'let the momentum come back.',
      'Yesterday slipped by. That happens. One small check in today and '
          'you are moving again.',
      'No catching up needed. Just do today\'s, and you are back on track.',
    ];
  }

  static List<String> _protectionLines(HabitNudge nudge) => [
    'It is still open today. A short session is enough to keep the run '
        'going.',
    'You have ${_days(nudge.streakDays)} behind you. A few minutes today '
        'keeps it alive.',
  ];

  static String bundleTitle(int count) => '$count habits are waiting for you';

  static String bundleBody(List<String> titles) =>
      '${_list(titles)} are all set for now. Tick off whichever is easiest '
      'first.';

  static String protectionTitle(List<HabitNudge> nudges) {
    if (nudges.length == 1) {
      return 'Protect your ${nudges.first.streakDays}-day streak';
    }
    return 'Your streaks are still open today';
  }

  static String protectionBody(List<HabitNudge> nudges) {
    if (nudges.length == 1) {
      return '${nudges.first.habitTitle} is still open today. A few minutes '
          'keeps the run going.';
    }
    return '${_list([for (final nudge in nudges) nudge.habitTitle])} are '
        'still open. A few minutes tonight keeps your runs going.';
  }

  static String comebackTitle(List<HabitNudge> nudges) => nudges.length == 1
      ? 'Pick ${nudges.first.habitTitle} back up today'
      : 'A fresh day for your habits';

  static String comebackBody(List<HabitNudge> nudges) {
    if (nudges.length == 1) return message(nudges.first);
    return 'Yesterday slipped by, and that is fine. Start with '
        '${nudges.first.habitTitle} and build from there.';
  }

  static String _days(int days) => days == 1 ? '1 day' : '$days days';

  static String _list(List<String> items) {
    if (items.length <= 1) return items.join();
    final head = items.sublist(0, items.length - 1).join(', ');
    return '$head and ${items.last}';
  }

  static int _pick(String key, int length) {
    var hash = 0;
    for (final unit in key.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash % length;
  }
}
