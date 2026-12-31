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
import 'package:floww/core/calisthenics/data/generated/cal_ladders_data.dart';
import 'package:floww/core/calisthenics/data/generated/cal_reference_data.dart';
import 'package:floww/core/calisthenics/models/cal_reference.dart';
import 'package:floww/core/training_content/data/generated/training_codecs.dart';
import 'package:floww/core/training_content/models/content_reader.dart';
import 'package:floww/core/training_content/services/training_content.dart';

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

  static const String skillsKey = 'skills';
  static const String stagesKey = 'skillStages';
  static const String guidesKey = 'guides';
  static const String laddersKey = 'ladders';
  static const String referenceKey = 'reference';

  static final ContentCache<List<CalExercise>> _allExercises = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.exercises,
      base: CalExercisesData.all,
      keyOf: (item) => item.id,
      toJson: calExerciseTo,
      fromJson: calExerciseFrom,
    ),
  );

  static final ContentCache<List<CalProgram>> _allPrograms = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.programs,
      base: CalProgramsData.all,
      keyOf: (item) => item.id,
      toJson: calProgramTo,
      fromJson: calProgramFrom,
    ),
  );

  static final ContentCache<List<CalDrill>> _allDrills = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.drills,
      base: CalRoutinesData.drills,
      keyOf: (item) => item.id,
      toJson: calDrillTo,
      fromJson: calDrillFrom,
    ),
  );

  static final ContentCache<List<CalSkill>> _allSkills = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.calisthenics,
      collection: skillsKey,
      base: CalSkillsData.skills,
      keyOf: (item) => item.id,
      toJson: calSkillTo,
      fromJson: calSkillFrom,
    ),
  );

  static final ContentCache<List<CalGuide>> _guides = ContentCache(
    () => TrainingContent.merged(
      domain: TrainingContent.calisthenics,
      collection: guidesKey,
      base: CalGuidesData.all,
      keyOf: (item) => item.skillId,
      toJson: calGuideTo,
      fromJson: calGuideFrom,
      keyField: 'skillId',
    ),
  );

  static final ContentCache<List<CalSkillStage>> _stages = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: stagesKey,
      base: CalSkillsData.stages,
      groupOf: (row) => row.skillId,
      identityOf: (group) => {'skillId': group},
      fromJson: calSkillStageFrom,
    ),
  );

  static final ContentCache<List<CalProgramDay>> _days = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.days,
      base: CalProgramsData.days,
      groupOf: (row) => row.programId,
      identityOf: _programIdentity,
      fromJson: calProgramDayFrom,
    ),
  );

  static final ContentCache<List<CalPeriodWeek>> _weeks = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.weeks,
      base: CalPeriodizationData.weeks,
      groupOf: (row) => row.programId,
      identityOf: _programIdentity,
      fromJson: calPeriodWeekFrom,
    ),
  );

  static final ContentCache<List<CalCalendarDay>> _calendar = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.days,
      base: CalCalendarData.days,
      groupOf: (row) => row.programId,
      identityOf: _programIdentity,
      fromJson: (reader) => CalCalendarDay(
        programId: reader.text('programId'),
        day: reader.whole('index'),
        estMinutes: reader.whole('estMinutes'),
        budgetMinutes: reader.whole('budgetMinutes'),
        weekday: reader.whole('weekday'),
      ),
    ),
  );

  static final ContentCache<List<CalSessionRow>> _rows = ContentCache(() {
    final names = TrainingContent.renamed(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.exercises,
      base: CalExercisesData.all,
      keyOf: (exercise) => exercise.id,
      nameOf: (exercise) => exercise.name,
    );
    final rows = TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.sessions,
      base: CalSessionsData.rows,
      groupOf: (row) => '${row.programId}|${row.week ?? 0}|${row.day}',
      identityOf: (group) {
        final [programId, week, day] = group.split('|');
        final number = int.parse(week);
        return {
          'programId': programId,
          'week': number == 0 ? null : number,
          'day': int.parse(day),
        };
      },
      fromJson: calSessionRowFrom,
    );
    if (names.isEmpty) return rows;
    return [
      for (final row in rows)
        if (names[row.exerciseId] case final name?)
          calSessionRowFrom(
            ContentReader({
              TrainingContent.nameField: name,
            }, calSessionRowTo(row)),
          )
        else
          row,
    ];
  });

  static final ContentCache<List<CalRoutineStep>> _steps = ContentCache(() {
    final names = TrainingContent.renamed(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.drills,
      base: CalRoutinesData.drills,
      keyOf: (drill) => drill.id,
      nameOf: (drill) => drill.name,
    );
    final steps = TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: TrainingContent.routines,
      base: CalRoutinesData.steps,
      groupOf: (row) => '${row.programId}|${row.day}',
      identityOf: (group) {
        final [programId, day] = group.split('|');
        return {'programId': programId, 'day': int.parse(day)};
      },
      fromJson: calRoutineStepFrom,
    );
    if (names.isEmpty) return steps;
    return [
      for (final step in steps)
        if (names[step.drillId] case final name?)
          calRoutineStepFrom(
            ContentReader({
              TrainingContent.nameField: name,
            }, calRoutineStepTo(step)),
          )
        else
          step,
    ];
  });

  static final ContentCache<List<CalLadderStep>> _ladders = ContentCache(
    () => TrainingContent.replacedRows(
      domain: TrainingContent.calisthenics,
      collection: laddersKey,
      base: CalLaddersData.steps,
      groupOf: (row) => row.ladderId,
      identityOf: (group) => {'ladderId': group},
      fromJson: calLadderStepFrom,
    ),
  );

  static List<T> _reference<T>(
    String key,
    List<T> base,
    T Function(ContentReader reader) fromJson,
  ) => TrainingContent.replacedRows(
    domain: TrainingContent.calisthenics,
    collection: referenceKey,
    base: base,
    groupOf: (_) => key,
    identityOf: (group) => const {},
    fromJson: fromJson,
    only: key,
  );

  static List<CalAerobicTarget> get aerobic =>
      _reference('aerobic', CalReferenceData.aerobic, calAerobicTargetFrom);

  static List<CalMobilityTarget> get mobility =>
      _reference('mobility', CalReferenceData.mobility, calMobilityTargetFrom);

  static List<CalAdaptation> get adaptations => _reference(
    'adaptations',
    CalReferenceData.adaptations,
    calAdaptationFrom,
  );

  static List<CalLadderStep> get ladderSteps => _ladders.value;

  static Map<String, dynamic> _programIdentity(String group) => {
    'programId': group,
  };

  static final ContentCache<Map<String, CalExercise>> _exercises = ContentCache(
    () => {for (final item in exercisesAll) item.id: item},
  );

  static final ContentCache<Map<String, CalProgram>> _programs = ContentCache(
    () => {for (final item in programs) item.id: item},
  );

  static final ContentCache<Map<String, CalProgram>> _byCourse = ContentCache(
    () => {
      for (final program in programs) program.courseId: program,
      for (final entry in legacyCourses.entries)
        entry.key: _programs.value[entry.value]!,
    },
  );

  static final ContentCache<Map<String, CalProgram>> _byCode = ContentCache(
    () => {for (final item in programs) item.code: item},
  );

  static final ContentCache<Map<String, CalSkill>> _skills = ContentCache(
    () => {for (final item in skills) item.id: item},
  );

  static final ContentCache<Map<String, CalDrill>> _drills = ContentCache(
    () => {for (final item in drills) item.id: item},
  );

  static final Map<String, CalScreen> _screens = {
    for (final screen in CalScreeningData.screens) screen.id: screen,
  };

  static List<CalProgram> get programs => _allPrograms.value;

  static List<CalExercise> get exercisesAll => _allExercises.value;

  static CalExercise? exercise(String id) => _exercises.value[id];

  static CalProgram? program(String? id) => _programs.value[id];

  static CalProgram? programOfCourse(String? course) => _byCourse.value[course];

  static CalProgram? programOfCode(String code) => _byCode.value[code];

  static bool isCourse(String? course) => _byCourse.value.containsKey(course);

  static CalProgram startProgramOf(CalLevel level) =>
      _programs.value[startPrograms[level]]!;

  static String? targetNameOf(CalLevel level) {
    final next = level.next;
    if (next == null) return null;
    return next.standing == level.standing
        ? startProgramOf(next).name
        : next.standing;
  }

  static List<CalProgram> programsOf(CalLevel level) => [
    for (final program in _allPrograms.value)
      if (program.level == level) program,
  ];

  static List<CalProgramDay> daysOf(String programId) => [
    for (final day in _days.value)
      if (day.programId == programId) day,
  ];

  static List<CalProgramDay> trainingDaysOf(String programId) => [
    for (final day in daysOf(programId))
      if (!day.isOptional) day,
  ];

  static CalProgramDay? dayOf(String programId, int index) {
    for (final day in _days.value) {
      if (day.programId == programId && day.index == index) return day;
    }
    return null;
  }

  static List<CalSessionRow> rowsOf(String programId, int day, int week) {
    final program = _programs.value[programId];
    if (program == null) return const [];
    final dayRows = [
      for (final row in _rows.value)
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
      for (final item in _weeks.value)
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
    for (final item in _weeks.value)
      if (item.programId == programId) item,
  ];

  static List<CalRoutineStep> routineOf(String programId, int day) => [
    for (final step in _steps.value)
      if (step.programId == programId && step.day == day) step,
  ]..sort((a, b) => a.seq.compareTo(b.seq));

  static CalDrill? drill(String id) => _drills.value[id];

  static List<CalDrill> get drills => _allDrills.value;

  static CalCalendarDay? calendarOf(String programId, int day) {
    for (final item in _calendar.value) {
      if (item.programId == programId && item.day == day) return item;
    }
    return null;
  }

  static CalSkill? skill(String? id) => _skills.value[id];

  static List<CalSkill> get skills => _allSkills.value;

  static List<CalSkillStage> stagesOf(String skillId) => [
    for (final stage in _stages.value)
      if (stage.skillId == skillId) stage,
  ]..sort((a, b) => a.stage.compareTo(b.stage));

  static CalSkillStage? stageOf(String skillId, int stage) {
    for (final item in _stages.value) {
      if (item.skillId == skillId && item.stage == stage) return item;
    }
    return null;
  }

  static CalSkillStage? stageOfExercise(String exerciseId) {
    for (final item in _stages.value) {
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
      row.mainLift ?? CalRowMetaData.mainLifts.contains(rowKeyOf(row));

  static CalParentSlot? parentOf(CalSessionRow row) =>
      CalRowMetaData.parents[rowKeyOf(row)];

  static CalSkillLock? lockOf(String skillId) {
    for (final lock in CalScreeningData.locks) {
      if (lock.skillId == skillId) return lock;
    }
    return null;
  }

  static CalGuide? guideOf(String skillId) {
    for (final guide in _guides.value) {
      if (guide.skillId == skillId) return guide;
    }
    return null;
  }

  static CalExercise? regressionOf(String id) =>
      _exercises.value[_exercises.value[id]?.regressionId];

  static CalExercise? progressionOf(String id) =>
      _exercises.value[_exercises.value[id]?.progressionId];
}
