import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/services/calisthenics_session_builder.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';

class CalisthenicsPlanMapper {
  CalisthenicsPlanMapper._();

  static const int prepReserve = 4;
  static const int defaultReserve = 2;
  static final RegExp _reserve = RegExp(r'RIR (\d)');

  static final Map<String, ExerciseCatalogEntry> _builtIn = {
    for (final exercise in WorkoutCatalogData.exercises) exercise.id: exercise,
  };

  static bool isCourse(String? course) => CalisthenicsLibrary.isCourse(course);

  static bool isPlan(WorkoutPlanEntity plan) => isEntries(plan.exercises);

  static bool isEntries(List<WorkoutEntryEntity> entries) =>
      entries.isNotEmpty &&
      entries.every((entry) => CalEntryKey.parse(entry.id) != null);

  static ExerciseCatalogEntry? exerciseOf(
    String id,
    Map<String, ExerciseCatalogEntry> catalog,
  ) => CalisthenicsCatalog.entryOf(id) ?? catalog[id] ?? _builtIn[id];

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
  }) {
    final calProgram = programOf(program);
    if (calProgram == null) return null;
    final calDay = CalisthenicsSessionBuilder.dayFor(
      calProgram,
      name: day.name,
      index: program.days.indexOf(day),
    );
    if (calDay == null) return null;
    final addOnId = CalisthenicsPathways.addOnFor(calProgram.id);
    return CalisthenicsSessionBuilder.build(
      program: calProgram,
      day: calDay,
      week: weekOf(calProgram, activeProgram, profile, date),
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
  }) {
    final session = sessionOf(
      date: date,
      day: day,
      program: program,
      activeProgram: activeProgram,
      profile: profile,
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
      insight: CalisthenicsCopy.readable(session.notes.join('\n\n')),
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
