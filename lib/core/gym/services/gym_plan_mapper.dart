import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/services/long_term_checkpoints.dart';
import 'package:floww/core/workout/models/key_slot.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_entry_key.dart';
import 'package:floww/core/gym/models/gym_period_week.dart';
import 'package:floww/core/gym/models/gym_plan.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_calendar.dart';
import 'package:floww/core/gym/services/gym_catalog.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_pathways.dart';
import 'package:floww/core/gym/services/gym_session_builder.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';

class GymSlot {
  const GymSlot({required this.day, required this.week});

  final GymProgramDay day;
  final int week;
}

class GymPlanMapper {
  GymPlanMapper._();

  static const int drillReserve = 4;
  static const int defaultReserve = 2;
  static const int maxRpe = 10;
  static final RegExp _rir = RegExp(r'RIR (\d)');
  static final RegExp _rpe = RegExp(r'RPE (\d+)(?:–(\d+))?');

  static bool isCourse(String? course) => GymLibrary.isCourse(course);

  static GymProgram? programOf(WorkoutProgramEntity program) =>
      GymLibrary.programOfCourse(program.course);

  static bool isPlan(WorkoutPlanEntity plan) => isEntries(plan.exercises);

  static bool isKeyPlan(WorkoutPlanEntity plan) =>
      sessionWeekOfPlan(plan)?.isKeySession ?? false;

  static KeySlot keySlotOf(
    DateTime date,
    List<WorkoutEntryEntity> entries, {
    bool? isKey,
  }) {
    final marks = <String>{};
    final heavy = <String>{};
    var key = false;
    for (final entry in entries) {
      final entryKey = GymEntryKey.parse(entry.id);
      final row = entryKey == null ? null : rowOf(entryKey);
      if (entryKey == null || row == null) continue;
      final program = GymLibrary.programOfCode(entryKey.programCode);
      final day = program?.days
          .where((day) => day.index == entryKey.day)
          .firstOrNull;
      key = key || (day?.isKey ?? false);
      if (row.isMainLift) marks.add(entry.exerciseId);
      for (final tag in row.tags) {
        if (tag.neverBackToBack) heavy.add(tag.code);
      }
    }
    return KeySlot(date: date, isKey: isKey ?? key, marks: marks, heavy: heavy);
  }

  static bool isEntries(List<WorkoutEntryEntity> entries) =>
      entries.isNotEmpty &&
      entries.every((entry) => GymEntryKey.parse(entry.id) != null);

  static GymSessionRow? rowOf(GymEntryKey key) {
    final program = GymLibrary.programOfCode(key.programCode);
    if (program == null || key.kind != GymItemKind.main) return null;
    final rows = GymLibrary.rowsOf(program.id, key.day);
    return key.seq < rows.length ? rows[key.seq] : null;
  }

  static Set<ProtectedArea> areasOf(GymSessionRow row, String exerciseId) {
    final swapped = exerciseId == row.exerciseId
        ? null
        : GymLibrary.exercise(exerciseId);
    final tags = swapped == null
        ? row.tags
        : [
            for (final tag in row.tags)
              if (swapped.tags.contains(tag)) tag,
          ];
    return {
      if (row.pattern == GymPattern.legs) ProtectedArea.legs,
      if (tags.contains(GymLoadTag.sp) || tags.contains(GymLoadTag.kn))
        ProtectedArea.legs,
      if (row.block == GymBlock.power || row.pattern == GymPattern.power)
        ProtectedArea.power,
      if (tags.contains(GymLoadTag.oh)) ProtectedArea.overhead,
      if (tags.contains(GymLoadTag.ef)) ProtectedArea.elbowFlexor,
    };
  }

  static Map<String, DoseRow> doseRowsOf(WorkoutPlanEntity plan) {
    final rows = <String, DoseRow>{};
    for (final entry in plan.exercises) {
      final key = GymEntryKey.parse(entry.id);
      if (key == null) continue;
      final row = rowOf(key);
      if (row == null) continue;
      rows[entry.id] = DoseRow(
        isPrehab: row.isPrehab,
        isMainLift: row.isMainLift,
        isMobility:
            row.block == GymBlock.mobility ||
            row.pattern == GymPattern.mobility,
        areas: areasOf(row, entry.exerciseId),
      );
    }
    return rows;
  }

  static SessionWeek sessionWeekOf(
    GymPeriodWeek period,
    GymProgram program, {
    bool isKey = false,
  }) => SessionWeek(
    isDeload: period.isDeload,
    isTest: period.isTest,
    isHeavy: period.isHeavy,
    blocksTopSets: period.isLearning || period.isDeload || period.isTest,
    isUltraBeginner: program.level == CalLevel.ub,
    isKeySession: isKey,
  );

  static SessionWeek? sessionWeekOfPlan(WorkoutPlanEntity plan) {
    for (final entry in plan.exercises) {
      final key = GymEntryKey.parse(entry.id);
      if (key == null) continue;
      final program = GymLibrary.programOfCode(key.programCode);
      if (program == null) continue;
      final day = program.days.where((day) => day.index == key.day).firstOrNull;
      return sessionWeekOf(
        GymLibrary.periodWeekOf(program.id, key.week),
        program,
        isKey: day?.isKey ?? false,
      );
    }
    return null;
  }

  static int reserveOf(GymPlannedItem item) {
    if (!item.isMain) return drillReserve;
    final rir = _rir.firstMatch(item.effort);
    if (rir != null) return int.parse(rir.group(1)!);
    final rpe = _rpe.firstMatch(item.effort);
    if (rpe != null) {
      return maxRpe - int.parse(rpe.group(2) ?? rpe.group(1)!);
    }
    return defaultReserve;
  }

  static List<ExerciseCueEntry> cuesOf(GymPlannedItem item) {
    if (!item.isMain) {
      return [
        ExerciseCueEntry(
          label: item.kind == GymItemKind.warmUp ? 'Warm-up' : 'Cooldown',
          text: [
            item.effort,
            item.dose,
            item.purpose,
          ].where((text) => text.isNotEmpty).join(' · '),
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
        ExerciseCueEntry(label: 'Effort', text: item.effort),
      if (item.loadGuide.isNotEmpty)
        ExerciseCueEntry(label: 'Load', text: item.loadGuide),
      if (item.rule.isNotEmpty)
        ExerciseCueEntry(label: 'Move up', text: item.rule),
      if (item.isMainLift)
        const ExerciseCueEntry(
          label: 'Ramp-up',
          text: 'Warm up to it: 50% × 8, 70% × 4, 85% × 2 (not working sets).',
        ),
      if (item.swapReason != null && item.defaultExerciseId != null)
        ExerciseCueEntry(
          label: 'Swap',
          text:
              'Replaces '
              '${GymLibrary.exercise(item.defaultExerciseId!)?.name ?? ''} '
              '(${item.swapReason})',
        ),
      if (item.caution.isNotEmpty)
        ExerciseCueEntry(label: 'Caution', text: item.caution),
    ];
  }

  static WorkoutEntryEntity? entryOf(
    GymPlannedItem item,
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    final exercise =
        GymCatalog.entryOf(item.exerciseId) ?? catalog[item.exerciseId];
    if (exercise == null) return null;
    final key = GymEntryKey.of(item);
    final timed = item.unit.isDuration;
    final entry = WorkoutEntryEntity.fromCatalog(
      exercise,
      id: key.idFor(exercise.id),
      section: key.section,
      sets: item.sets,
      reps: item.unit.secondsOf(item.min),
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

  static int trainingDatesUntil(ActiveProgramEntry active, DateTime date) {
    final end = active.programDateOf(date);
    var count = 0;
    for (
      var day = active.startDate;
      !day.isAfter(end);
      day = AppDateUtils.addDays(day, 1)
    ) {
      if (active.weekdays.contains(day.weekday)) count++;
    }
    return count;
  }

  static GymSlot? slotOf({
    required GymProgram program,
    required ProgramDayEntry day,
    required WorkoutProgramEntity entity,
    required ActiveProgramEntry activeProgram,
    required DateTime date,
  }) {
    final training = program.trainingDays;
    if (training.isEmpty) return null;
    if (GymPathways.isRolling(program, activeProgram.weekdays.length)) {
      final done = trainingDatesUntil(activeProgram, date) - 1;
      if (done < 0) return null;
      return GymSlot(
        day: training[done % training.length],
        week: (done ~/ training.length + 1).clamp(1, program.weeks),
      );
    }
    final gymDay = GymSessionBuilder.dayFor(
      program,
      name: day.name,
      index: entity.days.indexOf(day),
    );
    if (gymDay == null) return null;
    return GymSlot(
      day: gymDay,
      week: activeProgram.weekAt(date).clamp(1, program.weeks),
    );
  }

  static GymPlannedSession? sessionOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required GymProfile profile,
    int? week,
  }) {
    final gymProgram = programOf(program);
    if (gymProgram == null) return null;
    final slot = slotOf(
      program: gymProgram,
      day: day,
      entity: program,
      activeProgram: activeProgram,
      date: date,
    );
    if (slot == null) return null;
    return GymSessionBuilder.build(
      program: gymProgram,
      day: slot.day,
      week: (week ?? slot.week).clamp(1, gymProgram.weeks),
      profile: profile,
    );
  }

  static WorkoutPlanEntity? planOf({
    required DateTime date,
    required ProgramDayEntry day,
    required WorkoutProgramEntity program,
    required ActiveProgramEntry activeProgram,
    required Map<String, ExerciseCatalogEntry> catalog,
    required GymProfile profile,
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
    if (session == null || session.mains.isEmpty) return null;
    final entries = [for (final item in session.items) ?entryOf(item, catalog)];
    final gymProgram = session.program;
    final notes = [
      ...session.notes,
      ...GymCalendar.notesFor(
        gymProgram,
        activeProgram.weekdays,
        session.day.index,
      ),
      ?LongTermCheckpoints.noteOf(
        week: session.period.week,
        totalWeeks: gymProgram.weeks,
        deloadWeeks: {
          for (var week = 1; week <= gymProgram.weeks; week++)
            if (GymLibrary.periodWeekOf(gymProgram.id, week).isDeload) week,
        },
      ),
    ];
    return WorkoutPlanEntity(
      id: '${program.id}-${AppDateUtils.dateKey(date)}',
      date: AppDateUtils.dateOnly(date),
      name: session.day.name,
      focus: gymProgram.split,
      goal: GymCatalog.goalTextOf(gymProgram),
      insight: notes.join('\n'),
      durationMinutes: session.minutes,
      exercises: entries,
      programId: program.id,
      programLabel:
          '${gymProgram.name} · Week ${session.period.week} of '
          '${gymProgram.weeks} · ${session.period.phase}',
      isDeload: session.period.isDeload,
    );
  }
}
