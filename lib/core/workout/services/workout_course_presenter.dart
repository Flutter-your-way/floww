import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/data/generated/cal_gates_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/workout/models/workout_course_view_data.dart';
import 'package:floww/core/yoga/data/yoga_module_data.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class WorkoutCoursePresenter {
  WorkoutCoursePresenter._();

  static const int _percent = 100;

  static WorkoutCourseItem yoga({
    required ActiveProgramEntry active,
    required DateTime date,
    required Map<String, dynamic> answers,
  }) {
    final profile = YogaCourseService.profileOf(answers);
    final week = YogaCourseService.weekOf(active, date, profile);
    final courseWeek = YogaModuleData.weekAt(week);
    final total = YogaModuleData.weeks.length;
    return WorkoutCourseItem(
      eyebrow: '${YogaModuleData.brand} HATHA COURSE',
      title: 'Week $week of $total · ${courseWeek.title}',
      subtitle: courseWeek.summary,
      segments: _segmentsOf(week, total),
      facts: [
        const WorkoutCourseFact(
          icon: AppIcons.yoga,
          text: YogaModuleData.motto,
        ),
        for (final caution in profile.cautions)
          if (YogaModuleData.cautionNotes[caution] case final note?)
            WorkoutCourseFact(icon: AppIcons.shield, text: note),
        if (week >= total)
          const WorkoutCourseFact(
            icon: AppIcons.timer,
            text: YogaModuleData.teachingNote,
          ),
      ],
      actionLabel: 'Course & asana library',
      action: WorkoutCourseAction.openYogaCourse,
    );
  }

  static WorkoutCourseItem calisthenics({
    required CalProgram program,
    required ActiveProgramEntry active,
    required DateTime date,
    required CalisthenicsProfile profile,
  }) {
    final weekNumber = CalisthenicsPlanMapper.weekOf(
      program,
      active,
      profile,
      date,
    );
    final week = CalisthenicsLibrary.periodWeekOf(program.id, weekNumber);
    final results = profile.latestResults;
    final next = program.level.next;
    final balance = CalisthenicsSessionBuilder.weeklyBalance(
      program,
      weekNumber,
      profile,
    );
    final pending = CalisthenicsScreening.pendingOf(profile);
    final addOn = CalisthenicsPathways.addOnFor(program.id);
    return WorkoutCourseItem(
      eyebrow:
          'CALISTHENICS · ${CalisthenicsCopy.levelName(program.level).toUpperCase()}',
      title: CalisthenicsCopy.programName(program),
      subtitle:
          'Week $weekNumber of ${program.weeks} · ${week.phase} · '
          '${week.effort}. ${CalisthenicsCopy.readable(week.note)}',
      badgeLabel: week.isTest
          ? 'Test week'
          : week.isDeload
          ? 'Deload week'
          : null,
      segments: _segmentsOf(weekNumber, program.weeks),
      facts: [
        WorkoutCourseFact(
          icon: AppIcons.trendUp,
          text: next == null
              ? 'Top level. Rotate your primary and secondary skills each '
                    '12-week block.'
              : _gateTextOf(next, results, profile.usesAltGates),
        ),
        if (addOn != null)
          WorkoutCourseFact(
            icon: AppIcons.addHabit,
            text:
                '${CalisthenicsLibrary.program(addOn)?.name ?? 'The lower-body'} '
                'add-on runs after your Mon and Fri '
                'sessions, then one combined cooldown.',
          ),
        if (profile.state.pathwayNote case final note?)
          WorkoutCourseFact(
            icon: AppIcons.program,
            text: CalisthenicsCopy.readable(note),
          ),
        if (pending.isNotEmpty)
          WorkoutCourseFact(
            icon: AppIcons.shield,
            text:
                'Body check to do: '
                '${pending.map((s) => s.name.toLowerCase()).join(', ')}. '
                'Do it in Exercises to unlock skills.',
          ),
        WorkoutCourseFact(
          icon: AppIcons.progress,
          text:
              'This week: push ${balance.push} · pull ${balance.pull} hard sets'
              '${balance.pull < balance.push ? ' — pull is below push, add rows.' : '.'}',
        ),
        WorkoutCourseFact(icon: AppIcons.goal, text: program.goal),
        WorkoutCourseFact(
          icon: AppIcons.sleep,
          text: program.level.restGuidance,
        ),
      ],
      actionLabel: 'Calisthenics hub',
      action: WorkoutCourseAction.openLibrary,
    );
  }

  static String _gateTextOf(
    CalLevel next,
    Map<String, double> results,
    bool useAlt,
  ) {
    final score = CalisthenicsPlacement.scoreOf(next, results, useAlt: useAlt);
    return '${CalisthenicsCopy.levelName(next)} level test: ${score.passed} '
        'of ${score.counted} passed '
        '(${(CalGatesData.passThreshold * _percent).round()}% = '
        '${score.needed} to move up). Take the level-up test in your test '
        'week.';
  }

  static List<WorkoutCourseSegmentState> _segmentsOf(int current, int total) =>
      [
        for (var week = 1; week <= total; week++)
          week < current
              ? WorkoutCourseSegmentState.done
              : week == current
              ? WorkoutCourseSegmentState.current
              : WorkoutCourseSegmentState.upcoming,
      ];
}
