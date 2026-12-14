import 'package:floww/core/calisthenics/data/generated/cal_calendar_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_exercises_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_guides_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_periodization_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_programs_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_routines_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_row_meta_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_screening_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_sessions_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skill_rules_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_skills_data.dart';
import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_guide.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_parent_slot.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_screen.dart';
import 'package:floww/core/calisthenics/models/cal_session_row.dart';
import 'package:floww/core/calisthenics/models/cal_skill.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalisthenicsLibrary {
  CalisthenicsLibrary._();

  static const Map<CalLevel, String> startPrograms = {
    CalLevel.ub: 'UB-01',
    CalLevel.bg: 'BG-01',
    CalLevel.bi: 'BI-01',
    CalLevel.ia: 'IA-01',
    CalLevel.ad: 'AD-01',
  };

  static const Map<String, String> legacyCourses = {
    'calisthenics-l1': 'UB-01',
    'calisthenics-l2': 'BI-01',
    'calisthenics-l3': 'IA-01',
    'calisthenics-l4': 'AD-01',
  };

  static final Map<String, CalExercise> _exercises = {
    for (final exercise in CalExercisesData.all) exercise.id: exercise,
  };

  static final Map<String, CalProgram> _programs = {
    for (final program in CalProgramsData.all) program.id: program,
  };

  static final Map<String, CalProgram> _byCourse = {
    for (final program in CalProgramsData.all) program.courseId: program,
    for (final entry in legacyCourses.entries)
      entry.key: _programs[entry.value]!,
  };

  static final Map<String, CalProgram> _byCode = {
    for (final program in CalProgramsData.all) program.code: program,
  };

  static final Map<String, CalSkill> _skills = {
    for (final skill in CalSkillsData.skills) skill.id: skill,
  };

  static final Map<String, CalDrill> _drills = {
    for (final drill in CalRoutinesData.drills) drill.id: drill,
  };

  static final Map<String, CalScreen> _screens = {
    for (final screen in CalScreeningData.screens) screen.id: screen,
  };

  static List<CalProgram> get programs => CalProgramsData.all;

  static List<CalExercise> get exercisesAll => CalExercisesData.all;

  static CalExercise? exercise(String id) => _exercises[id];

  static CalProgram? program(String? id) => _programs[id];

  static CalProgram? programOfCourse(String? course) => _byCourse[course];

  static CalProgram? programOfCode(String code) => _byCode[code];

  static bool isCourse(String? course) => _byCourse.containsKey(course);

  static CalProgram startProgramOf(CalLevel level) =>
      _programs[startPrograms[level]]!;

  static String? targetNameOf(CalLevel level) {
    final next = level.next;
    if (next == null) return null;
    return next.standing == level.standing
        ? startProgramOf(next).name
        : next.standing;
  }

  static List<CalProgram> programsOf(CalLevel level) => [
    for (final program in CalProgramsData.all)
      if (program.level == level) program,
  ];

  static List<CalProgramDay> daysOf(String programId) => [
    for (final day in CalProgramsData.days)
      if (day.programId == programId) day,
  ];

  static List<CalProgramDay> trainingDaysOf(String programId) => [
    for (final day in daysOf(programId))
      if (!day.isOptional) day,
  ];

  static CalProgramDay? dayOf(String programId, int index) {
    for (final day in CalProgramsData.days) {
      if (day.programId == programId && day.index == index) return day;
    }
    return null;
  }

  static List<CalSessionRow> rowsOf(String programId, int day, int week) {
    final program = _programs[programId];
    if (program == null) return const [];
    final dayRows = [
      for (final row in CalSessionsData.rows)
        if (row.programId == programId && row.day == day) row,
    ];
    if (program.isTemplate) {
      return [
        for (final row in dayRows)
          if (row.isTemplate) row,
      ];
    }
    final weeks = {for (final row in dayRows) ?row.week};
    if (weeks.isEmpty) return const [];
    final target = weeks.contains(week)
        ? week
        : weeks.reduce((a, b) => (a - week).abs() <= (b - week).abs() ? a : b);
    return [
      for (final row in dayRows)
        if (row.week == target) row,
    ];
  }

  static CalPeriodWeek periodWeekOf(String programId, int week) {
    final weeks = [
      for (final item in CalPeriodizationData.weeks)
        if (item.programId == programId) item,
    ];
    for (final item in weeks) {
      if (item.week == week) return item;
    }
    return weeks.isEmpty
        ? CalPeriodWeek(
            programId: programId,
            week: week,
            phase: '',
            multiplier: 1,
            effectiveSets: 0,
            effort: '',
            note: '',
          )
        : weeks.last;
  }

  static List<CalPeriodWeek> periodOf(String programId) => [
    for (final item in CalPeriodizationData.weeks)
      if (item.programId == programId) item,
  ];

  static List<CalRoutineStep> routineOf(String programId, int day) => [
    for (final step in CalRoutinesData.steps)
      if (step.programId == programId && step.day == day) step,
  ]..sort((a, b) => a.seq.compareTo(b.seq));

  static CalDrill? drill(String id) => _drills[id];

  static List<CalDrill> get drills => CalRoutinesData.drills;

  static CalCalendarDay? calendarOf(String programId, int day) {
    for (final item in CalCalendarData.days) {
      if (item.programId == programId && item.day == day) return item;
    }
    return null;
  }

  static CalSkill? skill(String? id) => _skills[id];

  static List<CalSkill> get skills => CalSkillsData.skills;

  static List<CalSkillStage> stagesOf(String skillId) => [
    for (final stage in CalSkillsData.stages)
      if (stage.skillId == skillId) stage,
  ]..sort((a, b) => a.stage.compareTo(b.stage));

  static CalSkillStage? stageOf(String skillId, int stage) {
    for (final item in CalSkillsData.stages) {
      if (item.skillId == skillId && item.stage == stage) return item;
    }
    return null;
  }

  static CalSkillStage? stageOfExercise(String exerciseId) {
    for (final item in CalSkillsData.stages) {
      if (item.exerciseId == exerciseId) return item;
    }
    return null;
  }

  static CalLevelCaps capsOf(CalLevel level) =>
      CalSkillRulesData.caps.firstWhere((caps) => caps.level == level);

  static CalSlotRule? slotRuleOf(CalSlotType type) {
    for (final rule in CalSkillRulesData.slots) {
      if (rule.type == type) return rule;
    }
    return null;
  }

  static CalSlotType? slotTypeOfSkill(String skillId) {
    for (final rule in CalSkillRulesData.slots) {
      if (rule.tracks.contains(skillId)) return rule.type;
    }
    return null;
  }

  static CalLoadTag? tagOfSlot(CalSlotType type) => switch (type) {
    CalSlotType.sa => CalLoadTag.sa,
    CalSlotType.se => CalLoadTag.se,
    CalSlotType.wr => CalLoadTag.wr,
    CalSlotType.ef => CalLoadTag.ef,
    CalSlotType.sd => CalLoadTag.sd,
    CalSlotType.nl => null,
  };

  static CalScreen? screen(String id) => _screens[id];

  static List<CalScreen> get screens => CalScreeningData.screens;

  static List<CalJointHold> get jointHolds => CalScreeningData.jointHolds;

  static List<CalExerciseLock> get exerciseLocks =>
      CalScreeningData.exerciseLocks;

  static String rowKeyOf(CalSessionRow row) =>
      '${row.programId}|${row.week ?? 0}|${row.day}|${row.exerciseId}';

  static bool isMainLift(CalSessionRow row) =>
      CalRowMetaData.mainLifts.contains(rowKeyOf(row));

  static CalParentSlot? parentOf(CalSessionRow row) =>
      CalRowMetaData.parents[rowKeyOf(row)];

  static CalSkillLock? lockOf(String skillId) {
    for (final lock in CalScreeningData.locks) {
      if (lock.skillId == skillId) return lock;
    }
    return null;
  }

  static CalGuide? guideOf(String skillId) {
    for (final guide in CalGuidesData.all) {
      if (guide.skillId == skillId) return guide;
    }
    return null;
  }

  static CalExercise? regressionOf(String id) =>
      _exercises[_exercises[id]?.regressionId];

  static CalExercise? progressionOf(String id) =>
      _exercises[_exercises[id]?.progressionId];
}
