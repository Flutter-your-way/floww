import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/services/long_term_checkpoints.dart';
import 'package:floww/core/workout/models/key_slot.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_calendar.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_key_days.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_session_row.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class CalisthenicsPlanMapper {
  CalisthenicsPlanMapper._();

  static const int prepReserve = 4;
  static const int defaultReserve = 2;
  static final RegExp _reserve = RegExp(r'RIR (\d)');

  static final ContentCache<Map<String, ExerciseCatalogEntry>> _builtIn =
      ContentCache(
        () => {
          for (final exercise in WorkoutCatalogData.exercises)
            exercise.id: exercise,
        },
      );

  static bool isCourse(String? course) => CalisthenicsLibrary.isCourse(course);

  static const Set<String> heavyPhases = {
    'intensify',
    'peak',
    'intensification',
    'realization',
    'strength',
    'peaking',
  };
  static const Set<String> learningPhases = {'learn', 'foundations'};
  static const String zoneTwoId = 'EX-0301';

  static Set<ProtectedArea> areasOf(CalSessionRow row) => {
    for (final tag in row.tags)
      ?switch (tag) {
        CalLoadTag.sa => ProtectedArea.straightArm,
        CalLoadTag.se => ProtectedArea.shoulderExtension,
        CalLoadTag.ef => ProtectedArea.elbowFlexor,
        _ => null,
      },
    if (row.pattern == CalPattern.legs) ProtectedArea.legs,
    if (row.block == CalBlock.power) ProtectedArea.power,
  };

  static Map<String, DoseRow> doseRowsOf(WorkoutPlanEntity plan) {
    final rows = <String, DoseRow>{};
    for (final entry in plan.exercises) {
      final key = CalEntryKey.parse(entry.id);
      if (key == null || key.kind != CalItemKind.main) continue;
      final program = CalisthenicsLibrary.programOfCode(key.programCode);
      if (program == null) continue;
      final dayRows = CalisthenicsLibrary.rowsOf(
        program.id,
        key.day,
        key.week == 0 ? 1 : key.week,
      );
      if (key.seq >= dayRows.length) continue;
      final row = dayRows[key.seq];
      rows[entry.id] = DoseRow(
        isPrehab: row.block == CalBlock.prehab,
        isSkill: row.block == CalBlock.skill,
        isMainLift: CalisthenicsLibrary.isMainLift(row),
        isTest: row.block == CalBlock.test || row.isMaxTest,
        isMobility:
            row.block == CalBlock.mobility ||
            row.pattern == CalPattern.mobility,
        areas: areasOf(row),
      );
    }
    return rows;
  }

  static SessionWeek sessionWeekOf(CalPeriodWeek period, CalProgram program) {
    final phase = period.phase.toLowerCase();
    return SessionWeek(
      isDeload: period.isDeload,
      isTest: period.isTest,
      isHeavy: heavyPhases.any(phase.contains),
      blocksTopSets: learningPhases.any(phase.contains),
      isUltraBeginner: program.level == CalLevel.ub,
    );
  }

  static SessionWeek? sessionWeekOfPlan(
    WorkoutPlanEntity plan,
    WorkoutProgramEntity program,
    ActiveProgramEntry activeProgram,
    CalisthenicsProfile profile,
  ) {
    final calProgram = programOf(program);
    if (calProgram == null) return null;
    final week = weekOf(calProgram, activeProgram, profile, plan.date);
    final keyDays = CalisthenicsKeyDays.of(calProgram, profile, week);
    final day = [
      for (final entry in plan.exercises)
        if (CalEntryKey.parse(entry.id) case final key?) key.day,
    ].firstOrNull;
    return sessionWeekOf(
      CalisthenicsLibrary.periodWeekOf(calProgram.id, week),
      calProgram,
    ).withKeySession(day != null && keyDays.contains(day));
  }

  static bool isPlan(WorkoutPlanEntity plan) => isEntries(plan.exercises);

  static const Set<CalLoadTag> _backToBack = {CalLoadTag.ef, CalLoadTag.se};

  static KeySlot keySlotOf(
    DateTime date,
    List<WorkoutEntryEntity> entries, {
    bool isKey = false,
  }) {
    final marks = <String>{};
    final heavy = <String>{};
    for (final entry in entries) {
      final key = CalEntryKey.parse(entry.id);
      if (key == null || key.kind != CalItemKind.main) continue;
      final program = CalisthenicsLibrary.programOfCode(key.programCode);
      if (program == null) continue;
      final rows = CalisthenicsLibrary.rowsOf(
        program.id,
        key.day,
        key.week == 0 ? 1 : key.week,
      );
      if (key.seq >= rows.length) continue;
      final tags = rows[key.seq].tags;
      if (tags.contains(CalLoadTag.sa)) {
        marks.add(
          CalisthenicsLibrary.exercise(entry.exerciseId)?.skillId ??
              entry.exerciseId,
        );
      }
      for (final tag in tags) {
        if (_backToBack.contains(tag)) heavy.add(tag.code);
      }
    }
    return KeySlot(date: date, isKey: isKey, marks: marks, heavy: heavy);
  }

  static bool isEntries(List<WorkoutEntryEntity> entries) =>
      entries.isNotEmpty &&
      entries.every((entry) => CalEntryKey.parse(entry.id) != null);

  static ExerciseCatalogEntry? exerciseOf(
    String id,
    Map<String, ExerciseCatalogEntry> catalog,
  ) => CalisthenicsCatalog.entryOf(id) ?? catalog[id] ?? _builtIn.value[id];

  static int reserveOf(CalPlannedItem item) {
    if (!item.isMain) return prepReserve;
    final match = _reserve.firstMatch(item.effort);
    return match == null ? defaultReserve : int.parse(match.group(1)!);
  }

  static int targetOf(CalPlannedItem item) =>
      item.unit.secondsOf(item.min < 1 ? 1 : item.min);

  static List<ExerciseCueEntry> cuesOf(CalPlannedItem item) {
    if (!item.isMain) {
      return [
        ExerciseCueEntry(
          label: item.kind == CalItemKind.warmUp ? 'Warm-up' : 'Cooldown',
          text: CalisthenicsCopy.readable(
            [
              item.effort,
              item.dose,
              item.purpose,
            ].where((text) => text.isNotEmpty).join(' · '),
          ),
        ),
      ];
    }
    final range = item.min == item.max
        ? '${item.min}'
        : '${item.min}–${item.max}';
    return [
      ExerciseCueEntry(
        label: item.block?.label ?? 'Main',
        text: '${item.sets} × $range ${item.unit.code} · rest ${item.rest} s',
      ),
      if (item.effort.isNotEmpty)
        ExerciseCueEntry(
          label: 'Effort',
          text: CalisthenicsCopy.readable(item.effort),
        ),
      if (item.note.isNotEmpty)
        ExerciseCueEntry(
          label: 'Move up',
          text: CalisthenicsCopy.readable(item.note),
        ),
      if (item.block?.isFresh == true)
        const ExerciseCueEntry(
          label: 'Fresh',
          text: 'Do this early and stop before your form breaks.',
        ),
      if (item.skillId != null && item.stage != null)
        ExerciseCueEntry(
          label: 'Skill stage',
          text:
              '${CalisthenicsLibrary.skill(item.skillId)?.name ?? item.skillId} '
              '· stage ${item.stage}',
        ),
      if (item.swapReason != null && item.defaultExerciseId != null)
        ExerciseCueEntry(
          label: 'Swap',
          text:
              'Replaces '
              '${CalisthenicsLibrary.exercise(item.defaultExerciseId!)?.name ?? ''} '
              '(${CalisthenicsCopy.readable(item.swapReason!)})',
        ),
      if (item.equipmentNeeded)
        const ExerciseCueEntry(
          label: 'Equipment needed',
          text:
              'You did not list the kit for this move. Use the closest setup '
              'you have or swap it.',
        ),
      if (item.caution.isNotEmpty)
        ExerciseCueEntry(label: 'Caution', text: item.caution),
    ];
  }

  static WorkoutEntryEntity? entryOf(
    CalPlannedItem item,
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    final exercise = exerciseOf(item.exerciseId, catalog);
    if (exercise == null) return null;
    final key = CalEntryKey.of(item);
    final timed = item.unit.isDuration;
    final entry = WorkoutEntryEntity.fromCatalog(
      exercise,
      id: key.idFor(exercise.id),
      section: key.section,
      sets: item.sets,
      reps: targetOf(item),
      restSeconds: item.rest,
      repsInReserve: reserveOf(item),
    );
    return entry.copyWith(
      name: item.name,
      trackingMode: timed ? TrackingMode.duration : TrackingMode.reps,
      guidelines: [
        ...cuesOf(item),
        for (final cue in exercise.guidelines)
          if (cue.label != 'Caution') cue,
      ],
    );
  }

  static CalProgram? programOf(WorkoutProgramEntity program) =>
      CalisthenicsLibrary.programOfCourse(program.course);

  static int weekOf(
    CalProgram program,
    ActiveProgramEntry activeProgram,
    CalisthenicsProfile profile,
    DateTime date,
  ) {
    final state = profile.state;
    if (state.programId == program.id) {
      final week = state.weekAt(date, program.weeks);
      if (week != null) return week;
    }
    return activeProgram.weekAt(date).clamp(1, program.weeks);
  }

  static CalPlannedSession? sessionOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required CalisthenicsProfile profile,
    int? week,
  }) {
    final calProgram = programOf(program);
    if (calProgram == null) return null;
    final training = CalisthenicsLibrary.trainingDaysOf(calProgram.id);
    final rolling = CalisthenicsCalendar.isRolling(
      calProgram,
      activeProgram.weekdays.length,
    );
    final done = rolling
        ? GymPlanMapper.trainingDatesUntil(activeProgram, date) - 1
        : 0;
    if (rolling && done < 0) return null;
    final calDay = rolling
        ? training[done % training.length]
        : CalisthenicsSessionBuilder.dayFor(
            calProgram,
            name: day.name,
            index: program.days.indexOf(day),
          );
    if (calDay == null) return null;
    final addOnId = CalisthenicsPathways.addOnFor(calProgram.id);
    return CalisthenicsSessionBuilder.build(
      program: calProgram,
      day: calDay,
      week: week ?? weekOf(calProgram, activeProgram, profile, date),
      profile: profile,
      addOn: CalisthenicsLibrary.program(addOnId),
    );
  }

  static WorkoutPlanEntity? planOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, ExerciseCatalogEntry> catalog,
    required CalisthenicsProfile profile,
    int? week,
  }) {
    final session = sessionOf(
      date: date,
      day: day,
      program: program,
      activeProgram: activeProgram,
      profile: profile,
      week: week,
    );
    if (session == null) return null;
    final entries = [for (final item in session.items) ?entryOf(item, catalog)];
    if (!session.items.any((item) => item.isMain)) return null;
    final calProgram = session.program;
    return WorkoutPlanEntity(
      id: '${program.id}-${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: session.day.name,
      focus: calProgram.split,
      goal: calProgram.goal,
      insight: CalisthenicsCopy.readable(
        [
          ...session.notes,
          ...CalisthenicsCalendar.notesFor(calProgram, activeProgram.weekdays),
          ?LongTermCheckpoints.noteOf(
            week: session.week.week,
            totalWeeks: calProgram.weeks,
            deloadWeeks: {
              for (var week = 1; week <= calProgram.weeks; week++)
                if (CalisthenicsLibrary.periodWeekOf(
                  calProgram.id,
                  week,
                ).isDeload)
                  week,
            },
          ),
        ].join('\n'),
      ),
      durationMinutes: session.minutes,
      exercises: entries,
      programId: program.id,
      programLabel:
          '${CalisthenicsCopy.programName(calProgram)} · Week ${session.week.week} '
          'of ${calProgram.weeks} · ${session.week.phase}',
      isDeload: session.week.isDeload,
    );
  }
}
