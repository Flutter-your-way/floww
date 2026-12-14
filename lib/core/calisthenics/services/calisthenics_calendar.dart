import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/gym/services/gym_calendar.dart';

class CalisthenicsCalendar {
  const CalisthenicsCalendar._();

  static const Set<CalLoadTag> backToBack = {CalLoadTag.ef, CalLoadTag.se};

  static List<CalProgramDay> _training(CalProgram program) =>
      CalisthenicsLibrary.trainingDaysOf(program.id);

  static Set<CalLoadTag> tagsOf(String programId, int day) => {
    for (final row in CalisthenicsLibrary.rowsOf(programId, day, 1))
      ...row.tags,
  };

  static Set<String> straightArmSkillsOf(String programId, int day) => {
    for (final row in CalisthenicsLibrary.rowsOf(programId, day, 1))
      if (row.tags.contains(CalLoadTag.sa))
        CalisthenicsLibrary.exercise(row.exerciseId)?.skillId ?? row.exerciseId,
  };

  static bool isRolling(CalProgram program, int days) =>
      days > 0 && days < _training(program).length;

  static int optionalDays(CalProgram program, int days) {
    final training = _training(program).length;
    return days > training ? days - training : 0;
  }

  static String? daysNoteOf(CalProgram program, int days) {
    final training = _training(program).length;
    if (isRolling(program, days)) {
      return 'On $days days a week the $training program days rotate in '
          'order, so progress will be slower.';
    }
    final extra = optionalDays(program, days);
    if (extra == 0) return null;
    return 'Your other $extra ${extra == 1 ? 'day is' : 'days are'} optional '
        'Zone-2 & mobility, never extra strength.';
  }

  static List<String> check(CalProgram program, List<int> weekdays) {
    final days = _training(program);
    if (weekdays.length != days.length) return const [];
    final tags = [for (final day in days) tagsOf(program.id, day.index)];
    final skills = [
      for (final day in days) straightArmSkillsOf(program.id, day.index),
    ];
    final issues = <String>[];
    for (var later = 0; later < days.length; later++) {
      for (var earlier = 0; earlier < later; earlier++) {
        if (!GymCalendar.adjacent(weekdays[earlier], weekdays[later])) continue;
        final first = GymCalendar.nameOf(weekdays[earlier]);
        final second = GymCalendar.nameOf(weekdays[later]);
        final clash = [
          for (final tag in backToBack)
            if (tags[earlier].contains(tag) && tags[later].contains(tag)) tag,
        ];
        final sameSkill = skills[earlier].intersection(skills[later]);
        if (clash.isEmpty && sameSkill.isEmpty) continue;
        final suggestion = GymCalendar.freeDayFor(
          weekdays[later],
          weekdays,
          (candidate) => [
            for (var index = 0; index < days.length; index++)
              if (index != later &&
                  (tags[index]
                          .intersection(tags[later])
                          .any(backToBack.contains) ||
                      skills[index].intersection(skills[later]).isNotEmpty))
                weekdays[index],
          ].any((day) => GymCalendar.adjacent(day, candidate)),
        );
        final reason = clash.isNotEmpty
            ? '${clash.map((tag) => tag.code).join(' and ')} work lands on '
                  '$first and $second back to back.'
            : 'The same straight-arm skill comes back within 48 h on $second.';
        issues.add(
          suggestion == null
              ? reason
              : '$reason Move $second to ${GymCalendar.nameOf(suggestion)}?',
        );
      }
    }
    return issues;
  }

  static List<String> notesFor(CalProgram program, List<int> weekdays) => [
    ?daysNoteOf(program, weekdays.length),
    ...check(program, weekdays),
  ];
}
