import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';

enum GymCalendarIssueKind { backToBack, mainLiftSpacing, overCap }

class GymCalendarIssue {
  const GymCalendarIssue({
    required this.kind,
    required this.dayIndex,
    required this.message,
    this.tag,
    this.suggestedWeekday,
  });

  final GymCalendarIssueKind kind;
  final int dayIndex;
  final String message;
  final GymLoadTag? tag;
  final int? suggestedWeekday;
}

class GymCalendar {
  GymCalendar._();

  static const List<String> weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const Map<CalLevel, Map<GymLoadTag, int>> caps = {
    CalLevel.ub: {
      GymLoadTag.sp: 0,
      GymLoadTag.kn: 1,
      GymLoadTag.oh: 1,
      GymLoadTag.ef: 0,
    },
    CalLevel.bg: {
      GymLoadTag.sp: 2,
      GymLoadTag.kn: 2,
      GymLoadTag.oh: 2,
      GymLoadTag.ef: 1,
    },
    CalLevel.bi: {
      GymLoadTag.sp: 2,
      GymLoadTag.kn: 2,
      GymLoadTag.oh: 2,
      GymLoadTag.ef: 2,
    },
    CalLevel.ia: {
      GymLoadTag.sp: 2,
      GymLoadTag.kn: 3,
      GymLoadTag.oh: 2,
      GymLoadTag.ef: 2,
    },
    CalLevel.ad: {
      GymLoadTag.sp: 3,
      GymLoadTag.kn: 3,
      GymLoadTag.oh: 3,
      GymLoadTag.ef: 2,
    },
  };

  static String nameOf(int weekday) => weekdayNames[(weekday - 1) % 7];

  static Set<GymLoadTag> tagsOf(String programId, int day) => {
    for (final row in GymLibrary.rowsOf(programId, day)) ...row.tags,
  };

  static Set<String> mainLiftsOf(String programId, int day) => {
    for (final row in GymLibrary.rowsOf(programId, day))
      if (row.isMainLift && row.tags.isNotEmpty) row.exerciseId,
  };

  static bool adjacent(int a, int b) {
    final gap = (a - b).abs();
    return gap == 1 || gap == 6;
  }

  static int? freeDayFor(
    int weekday,
    List<int> taken,
    bool Function(int candidate) clashes,
  ) {
    for (var step = 1; step < 7; step++) {
      final candidate = (weekday - 1 + step) % 7 + 1;
      if (taken.contains(candidate)) continue;
      if (!clashes(candidate)) return candidate;
    }
    return null;
  }

  static List<GymCalendarIssue> check(GymProgram program, List<int> weekdays) {
    final days = program.trainingDays;
    if (weekdays.length != days.length) return const [];
    final issues = <GymCalendarIssue>[];
    final tags = [for (final day in days) tagsOf(program.id, day.index)];
    final lifts = [for (final day in days) mainLiftsOf(program.id, day.index)];
    for (var later = 0; later < days.length; later++) {
      for (var earlier = 0; earlier < later; earlier++) {
        if (!adjacent(weekdays[earlier], weekdays[later])) continue;
        for (final tag in GymLoadTag.values) {
          if (!tag.neverBackToBack) continue;
          if (!tags[earlier].contains(tag) || !tags[later].contains(tag)) {
            continue;
          }
          final others = [
            for (var index = 0; index < days.length; index++)
              if (index != later && tags[index].contains(tag)) weekdays[index],
          ];
          final suggestion = freeDayFor(
            weekdays[later],
            weekdays,
            (candidate) => others.any((day) => adjacent(day, candidate)),
          );
          issues.add(
            GymCalendarIssue(
              kind: GymCalendarIssueKind.backToBack,
              dayIndex: days[later].index,
              tag: tag,
              suggestedWeekday: suggestion,
              message:
                  'Heavy ${tag == GymLoadTag.sp ? 'spine' : 'elbow'} work lands '
                  'on ${nameOf(weekdays[earlier])} and ${nameOf(weekdays[later])} '
                  'back to back.'
                  '${suggestion == null ? '' : ' Move ${nameOf(weekdays[later])} to ${nameOf(suggestion)}?'}',
            ),
          );
        }
        if (lifts[earlier].intersection(lifts[later]).isNotEmpty) {
          issues.add(
            GymCalendarIssue(
              kind: GymCalendarIssueKind.mainLiftSpacing,
              dayIndex: days[later].index,
              message:
                  'The same main lift comes back within 48 h on '
                  '${nameOf(weekdays[later])}. Keep a day between them.',
            ),
          );
        }
      }
    }
    final levelCaps = caps[program.level] ?? const {};
    for (final entry in levelCaps.entries) {
      final count = tags.where((set) => set.contains(entry.key)).length;
      if (count > entry.value) {
        issues.add(
          GymCalendarIssue(
            kind: GymCalendarIssueKind.overCap,
            dayIndex: days.last.index,
            tag: entry.key,
            message:
                '${entry.key.code} days this week: $count of ${entry.value} '
                'allowed at ${program.level.title}.',
          ),
        );
      }
    }
    return issues;
  }

  static List<String> notesFor(
    GymProgram program,
    List<int> weekdays,
    int dayIndex,
  ) => [
    for (final issue in check(program, weekdays))
      if (issue.dayIndex == dayIndex) issue.message,
  ];
}
