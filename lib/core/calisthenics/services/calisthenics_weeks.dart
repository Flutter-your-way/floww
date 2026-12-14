import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_week_progress.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_progression.dart';

class CalisthenicsWeeks {
  const CalisthenicsWeeks._();

  static bool _isProgramSession(
    WorkoutSessionEntity session,
    CalProgram program,
  ) => session.exercises.any((entry) {
    final key = CalEntryKey.parse(entry.id);
    return key != null && key.programCode == program.code;
  });

  static List<WorkoutSessionEntity> sessionsOf(
    CalProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) => [
    for (final session in history)
      if (session.isCompleted &&
          (since == null || !session.startedAt.isBefore(since)) &&
          _isProgramSession(session, program))
        session,
  ]..sort((a, b) => a.startedAt.compareTo(b.startedAt));

  static bool metStandard(WorkoutSessionEntity session) {
    for (final entry in session.exercises) {
      final key = CalEntryKey.parse(entry.id);
      if (key == null || key.kind != CalItemKind.main) continue;
      final program = CalisthenicsLibrary.programOfCode(key.programCode);
      if (program == null) continue;
      final rows = CalisthenicsLibrary.rowsOf(
        program.id,
        key.day,
        key.week == 0 ? 1 : key.week,
      );
      if (key.seq >= rows.length || rows[key.seq].block != CalBlock.strength) {
        continue;
      }
      if (!CalisthenicsProgression.hitTarget(entry) ||
          !CalisthenicsProgression.isClean(entry)) {
        return false;
      }
    }
    return true;
  }

  static int doneOf(
    CalProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) => [
    for (final session in history)
      if (session.isCompleted &&
          (since == null || !session.startedAt.isBefore(since)) &&
          _isProgramSession(session, program) &&
          (program.isTemplate || metStandard(session)))
        session,
  ].length;

  static const Set<String> gatedPrograms = {'UB-02', 'UB-03'};
  static const int maxRepeats = 2;
  static const int phaseWeeks = 3;

  static const Map<String, List<int>> midTestTargets = {
    'UB-02|4': [15],
    'UB-02|8': [12],
    'UB-02|12': [10],
    'UB-03|4': [10, 5],
    'UB-03|8': [10, 5],
    'UB-03|12': [1],
  };

  static bool isGated(CalProgram program) => gatedPrograms.contains(program.id);

  static List<int>? testTargetsOf(CalProgram program, int week) =>
      midTestTargets['${program.id}|$week'];

  static bool? passedTest(
    CalProgram program,
    int week,
    List<WorkoutSessionEntity> block,
  ) {
    final targets = testTargetsOf(program, week);
    if (targets == null) return null;
    final results = <int>[];
    for (final session in block) {
      for (final entry in session.exercises) {
        final key = CalEntryKey.parse(entry.id);
        if (key == null ||
            key.kind != CalItemKind.main ||
            key.programCode != program.code ||
            key.week != week) {
          continue;
        }
        final rows = CalisthenicsLibrary.rowsOf(program.id, key.day, week);
        if (key.seq >= rows.length || !rows[key.seq].isMaxTest) continue;
        if (entry.workingSetCount == 0) continue;
        results.add(CalisthenicsProgression.bestOf(entry));
      }
    }
    if (results.length < targets.length) return null;
    for (var i = 0; i < targets.length; i++) {
      if (results[i] < targets[i]) return false;
    }
    return true;
  }

  static CalWeekProgress progressOf(
    CalProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) {
    final days = CalisthenicsLibrary.trainingDaysOf(program.id).length;
    if (days == 0) return CalWeekProgress.start;
    final sessions = sessionsOf(program, history, since: since);
    var week = 1;
    var repeats = 0;
    var testFails = 0;
    var regress = 0;
    String? note;
    final block = <WorkoutSessionEntity>[];
    for (final session in sessions) {
      if (block.isEmpty) {
        regress = 0;
        note = null;
      }
      block.add(session);
      if (block.length < days) continue;
      final test = passedTest(program, week, block);
      if (test == true) {
        testFails = 0;
        repeats = 0;
        note = week >= program.weeks
            ? 'Final test passed: retest your Beginner gates in the '
                  'Calisthenics hub.'
            : 'Week $week test passed: on to week ${week + 1}.';
        week += 1;
      } else if (test == false) {
        testFails += 1;
        repeats = 0;
        if (testFails == 1) {
          week = (week - phaseWeeks).clamp(1, program.weeks);
          note =
              'Week ${week + phaseWeeks} test missed: repeating weeks '
              '$week–${week + phaseWeeks - 1} once, then the test again.';
        } else {
          testFails = 0;
          regress = 1;
          note =
              'Second test miss: WAVE stepped your strength moves back one '
              'step. You keep the program week.';
          week += 1;
        }
      } else if (block.every(metStandard)) {
        repeats = 0;
        week += 1;
      } else {
        repeats += 1;
        if (repeats >= maxRepeats) {
          repeats = 0;
          regress = 1;
          note =
              'Week $week missed its standard twice: WAVE stepped your '
              'strength moves back one step.';
        } else {
          note =
              'Week $week repeats: every strength set needs the bottom of its '
              'range, clean, before the week moves on.';
        }
      }
      block.clear();
    }
    return CalWeekProgress(
      week: week.clamp(1, program.weeks),
      repeats: repeats,
      testFails: testFails,
      regressSteps: block.isEmpty ? regress : 0,
      note: block.isEmpty ? note : null,
    );
  }

  static int weekOf(
    CalProgram program,
    List<WorkoutSessionEntity> history, {
    DateTime? since,
  }) {
    if (isGated(program)) {
      return progressOf(program, history, since: since).week;
    }
    final days = CalisthenicsLibrary.trainingDaysOf(program.id).length;
    if (days == 0) return 1;
    final week = 1 + doneOf(program, history, since: since) ~/ days;
    return week.clamp(1, program.weeks);
  }
}
