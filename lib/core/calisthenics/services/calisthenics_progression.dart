import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';

class CalRange {
  const CalRange(this.min, this.max, this.unit);

  final int min;
  final int max;
  final CalUnit unit;

  int get minTarget => unit.secondsOf(min);

  int get maxTarget => unit.secondsOf(max);
}

class CalAdaptResult {
  const CalAdaptResult({required this.plan, required this.stages});

  final WorkoutPlanEntity plan;
  final Map<String, int> stages;
}

enum CalChange { none, advanced, regressed }

class CalisthenicsProgression {
  CalisthenicsProgression._();

  static const int consecutive = 2;
  static const int shortBreakDays = 10;
  static const int longBreakDays = 28;
  static const double shortBreakVolume = 0.7;
  static const double longBreakVolume = 0.6;
  static const int painRegress = 3;
  static const int painStop = 5;
  static const int rampSets = 2;
  static const int timedSteps = 4;
  static const int repStep = 1;
  static const int minSets = 1;
  static const int maxReasons = 4;
  static const int strongPullUps = 12;
  static const double lightStart = 0.05;
  static const double heavyStart = 0.10;
  static const double loadStep = 2.5;
  static const double stallDrop = 0.9;
  static const double loadRounding = 0.5;
  static const int easyReserve = 2;
  static final RegExp _dose = RegExp(r'(\d+)\s*×\s*(\d+)(?:–(\d+))?');

  static List<WorkoutEntryEntity> historyOf(
    List<WorkoutSessionEntity> sessions,
    CalEntryKey key,
  ) {
    final sorted = [
      for (final session in sessions)
        if (session.isCompleted) session,
    ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return [
      for (final session in sorted)
        for (final entry in session.exercises)
          if (entry.id.startsWith(key.prefix) && entry.workingSetCount > 0)
            entry,
    ];
  }

  static int valueOf(WorkoutEntryEntity entry, LoggedSetEntry set) =>
      entry.isTimed ? set.durationSeconds ?? 0 : set.reps;

  static bool isClean(WorkoutEntryEntity entry) =>
      entry.workingSets.every((set) => set.form != SetForm.broke);

  static int painOf(WorkoutEntryEntity entry) => entry.workingSets.fold(
    0,
    (max, set) => (set.painScore ?? 0) > max ? set.painScore! : max,
  );

  static bool hitTarget(WorkoutEntryEntity entry) {
    final working = entry.workingSets;
    if (working.length < entry.targetSets) return false;
    return working.every((set) => valueOf(entry, set) >= entry.targetReps);
  }

  static bool hitTop(WorkoutEntryEntity entry, int top) {
    final working = entry.workingSets;
    if (working.length < entry.targetSets || !isClean(entry)) return false;
    return working.every((set) => valueOf(entry, set) >= top);
  }

  static bool fellShort(WorkoutEntryEntity entry, int min) {
    var best = 0;
    for (final set in entry.workingSets) {
      final value = valueOf(entry, set);
      if (value > best) best = value;
    }
    return best < min ||
        entry.workingSets.any((set) => set.form == SetForm.broke);
  }

  static CalProgram? programOfKey(CalEntryKey key) =>
      CalisthenicsLibrary.programOfCode(key.programCode);

  static CalRange rangeOf(CalEntryKey key, String exerciseId) {
    final stage = CalisthenicsLibrary.stageOfExercise(exerciseId);
    final program = programOfKey(key);
    if (program != null) {
      final rows = CalisthenicsLibrary.rowsOf(
        program.id,
        key.day,
        key.week == 0 ? 1 : key.week,
      );
      if (key.seq < rows.length && rows[key.seq].exerciseId == exerciseId) {
        final row = rows[key.seq];
        return CalRange(row.minValue, row.maxValue, row.unit);
      }
    }
    if (stage != null) {
      return CalRange(stage.min.round(), stage.max.round(), stage.unit);
    }
    final exercise = CalisthenicsLibrary.exercise(exerciseId);
    final match = exercise == null ? null : _dose.firstMatch(exercise.dose);
    if (exercise == null || match == null) {
      return const CalRange(1, 1, CalUnit.reps);
    }
    final low = int.parse(match.group(2)!);
    final high = int.tryParse(match.group(3) ?? '') ?? low;
    return CalRange(low, high, exercise.unit);
  }

  static bool _isRamped(CalExercise exercise) {
    final name = exercise.name.toLowerCase();
    return exercise.type == CalExerciseType.eccentric ||
        name.contains('nordic') ||
        name.contains('negative') ||
        name.contains('weighted');
  }

  static bool _isWeighted(CalExercise exercise) =>
      exercise.name.toLowerCase().contains('weighted');

  static DateTime? _lastSessionDate(
    List<WorkoutSessionEntity> history,
    DateTime before,
  ) {
    DateTime? last;
    for (final session in history) {
      if (!session.isCompleted) continue;
      if (!session.exercises.any(
        (entry) => CalEntryKey.parse(entry.id) != null,
      )) {
        continue;
      }
      if (!session.startedAt.isBefore(before)) continue;
      if (last == null || session.startedAt.isAfter(last)) {
        last = session.startedAt;
      }
    }
    return last;
  }

  static bool _everDid(List<WorkoutSessionEntity> history, String exerciseId) =>
      history.any(
        (session) =>
            session.isCompleted &&
            session.exercises.any(
              (entry) =>
                  entry.exerciseId == exerciseId && entry.workingSetCount > 0,
            ),
      );

  static WorkoutPlanEntity adapt(
    WorkoutPlanEntity plan, {
    required List<WorkoutSessionEntity> history,
    required Map<String, ExerciseCatalogEntry> catalog,
    required CalisthenicsProfile profile,
    required WorkoutReadiness readiness,
  }) => adaptWithStages(
    plan,
    history: history,
    catalog: catalog,
    profile: profile,
    readiness: readiness,
  ).plan;

  static CalAdaptResult adaptWithStages(
    WorkoutPlanEntity plan, {
    required List<WorkoutSessionEntity> history,
    required Map<String, ExerciseCatalogEntry> catalog,
    required CalisthenicsProfile profile,
    required WorkoutReadiness readiness,
  }) {
    final reasons = <String>[];
    final stages = <String, int>{};
    final last = _lastSessionDate(history, plan.date);
    final daysOff = last == null ? 0 : plan.date.difference(last).inDays;
    final breakStages = daysOff >= longBreakDays
        ? 2
        : daysOff >= shortBreakDays
        ? 1
        : 0;
    final breakVolume = daysOff >= longBreakDays
        ? longBreakVolume
        : daysOff >= shortBreakDays
        ? shortBreakVolume
        : 1.0;
    if (breakStages > 0) {
      reasons.add(
        'Welcome back after $daysOff days off: WAVE stepped skills back '
        '$breakStages stage${breakStages == 1 ? '' : 's'} at '
        '${(breakVolume * 100).round()}% volume this week.',
      );
    }
    final exercises = <WorkoutEntryEntity>[];
    for (final entry in plan.exercises) {
      final key = CalEntryKey.parse(entry.id);
      if (key == null || key.kind != CalItemKind.main) {
        exercises.add(entry);
        continue;
      }
      final adapted = _adaptEntry(
        entry,
        key,
        history: history,
        catalog: catalog,
        profile: profile,
        readiness: readiness,
        breakStages: breakStages,
        breakVolume: breakVolume,
        reasons: reasons,
        stages: stages,
      );
      if (adapted != null) exercises.add(adapted);
    }
    final notes = <String>[
      if (readiness.isLow)
        'Readiness is low (${readiness.reasons.join(', ')}): skills are '
            'technique-only today and WAVE trimmed a set from each main move.',
      if (readiness.isHigh)
        'Readiness is high (${readiness.reasons.join(', ')}): a good day to '
            'chase the top of your ranges.',
      ...reasons.take(maxReasons),
    ];
    return CalAdaptResult(
      plan: plan.copyWith(
        exercises: exercises,
        isAdapted: true,
        insight: notes.isEmpty
            ? plan.insight
            : '${plan.insight}\n\n${notes.join('\n')}',
      ),
      stages: stages,
    );
  }

  static WorkoutEntryEntity? _adaptEntry(
    WorkoutEntryEntity entry,
    CalEntryKey key, {
    required List<WorkoutSessionEntity> history,
    required Map<String, ExerciseCatalogEntry> catalog,
    required CalisthenicsProfile profile,
    required WorkoutReadiness readiness,
    required int breakStages,
    required double breakVolume,
    required List<String> reasons,
    required Map<String, int> stages,
  }) {
    final exercise = CalisthenicsLibrary.exercise(entry.exerciseId);
    if (exercise == null || exercise.category == CalCategory.assessment) {
      return entry;
    }
    final slotHistory = historyOf(history, key);
    final sameMove = [
      for (final item in slotHistory)
        if (item.exerciseId == entry.exerciseId) item,
    ];
    var targetId = entry.exerciseId;
    var change = CalChange.none;
    var targetSets = entry.targetSets;

    final lastPain = sameMove.isEmpty ? 0 : painOf(sameMove.first);
    if (lastPain >= painStop) {
      reasons.add(
        '${exercise.name} is off today: pain ≥$painStop/10 last time. Stop '
        'that exercise and see a physio or doctor if it lasts beyond 48 h.',
      );
      return null;
    }
    final regressSteps = breakStages + (lastPain >= painRegress ? 1 : 0);
    if (lastPain >= painRegress) {
      reasons.add(
        '${exercise.name}: pain $lastPain/10 last time, so WAVE stepped back '
        'one stage. 0–2/10 is fine to continue.',
      );
    }
    if (regressSteps > 0) {
      for (var step = 0; step < regressSteps; step++) {
        final down = _regressionOf(targetId, profile);
        if (down == null) break;
        targetId = down;
        change = CalChange.regressed;
      }
      if (breakVolume < 1) {
        targetSets = (targetSets * breakVolume).round().clamp(minSets, 99);
      }
    } else {
      final range = rangeOf(key, entry.exerciseId);
      final recent = sameMove.take(consecutive).toList();
      if (recent.length == consecutive &&
          recent.every((item) => hitTop(item, range.maxTarget))) {
        final up = _progressionOf(entry.exerciseId, key, profile);
        if (up != null) {
          targetId = up;
          change = CalChange.advanced;
        } else if (exercise.skillId != null) {
          reasons.add(
            '${exercise.name} mastered: keep it once a week for maintenance '
            'and pick a new skill track in the Calisthenics hub.',
          );
        }
      } else if (recent.length == consecutive &&
          recent.every((item) => fellShort(item, range.minTarget))) {
        final down = _regressionOf(entry.exerciseId, profile);
        if (down != null) {
          targetId = down;
          change = CalChange.regressed;
        } else if (targetSets > minSets) {
          targetSets -= 1;
          reasons.add(
            '${exercise.name}: one set fewer this week so every rep stays '
            'clean.',
          );
        }
      }
    }

    final target = CalisthenicsLibrary.exercise(targetId) ?? exercise;
    final stage = CalisthenicsLibrary.stageOfExercise(target.id);
    if (stage != null) {
      if (change != CalChange.none ||
          !profile.state.stages.containsKey(stage.skillId)) {
        stages[stage.skillId] = stage.stage;
      }
    }
    switch (change) {
      case CalChange.advanced:
        reasons.add(
          'Level up: ${target.name} — you hit the top of the range with clean '
          'form two sessions in a row.',
        );
      case CalChange.regressed:
        if (breakStages == 0 && lastPain < painRegress) {
          reasons.add(
            'Stepping back to ${target.name}: form broke before the minimum '
            'two sessions running.',
          );
        }
      case CalChange.none:
        break;
    }

    final range = rangeOf(key, target.id);
    var targetValue = range.minTarget;
    if (change == CalChange.none && sameMove.isNotEmpty) {
      targetValue = _doubleProgression(sameMove.first, range);
      if (targetValue > entry.targetReps) {
        reasons.add(
          '${target.name}: aim for ${_label(targetValue, range.unit)} — you hit '
          'every set cleanly last time.',
        );
      }
    }
    if (_isRamped(target) && !_everDid(history, target.id)) {
      targetSets = targetSets > rampSets ? rampSets : targetSets;
      reasons.add(
        '${target.name}: first exposure, so start with $targetSets sets and add '
        'one rep per week. Expect some soreness.',
      );
    }
    final weight = _weightOf(entry, target, sameMove, range, profile);

    var adapted = target.id == entry.exerciseId
        ? entry.copyWith(targetReps: targetValue, targetSets: targetSets)
        : _swapped(entry, key, target.id, targetSets, targetValue, catalog);
    if (weight != null) adapted = adapted.copyWith(targetWeightKg: weight);
    return _withReadiness(adapted, readiness, exercise);
  }

  static String _label(int value, CalUnit unit) =>
      unit.isDuration ? '$value s' : '$value ${unit.code}';

  static int _doubleProgression(WorkoutEntryEntity last, CalRange range) {
    final low = range.minTarget;
    final high = range.maxTarget;
    final base = last.targetReps.clamp(low, high);
    if (!hitTarget(last) || !isClean(last)) return base;
    final step = range.unit.isDuration
        ? ((high - low) / timedSteps).round().clamp(1, high)
        : repStep;
    return (base + step).clamp(low, high);
  }

  static double? _weightOf(
    WorkoutEntryEntity entry,
    CalExercise exercise,
    List<WorkoutEntryEntity> sameMove,
    CalRange range,
    CalisthenicsProfile profile,
  ) {
    if (!_isWeighted(exercise)) return null;
    final bodyweight = profile.bodyweightKg;
    double round(double value) => (value / loadRounding).round() * loadRounding;
    final loaded = [
      for (final item in sameMove)
        for (final set in item.workingSets)
          if ((set.weightKg ?? 0) > 0) set.weightKg!,
    ];
    if (loaded.isEmpty) {
      if (bodyweight == null) return null;
      final pullUps = profile.latestResults['cal_max_pullups'] ?? 0;
      final share = pullUps >= strongPullUps ? heavyStart : lightStart;
      return round(bodyweight * share);
    }
    final current = sameMove.first.workingSets
        .map((set) => set.weightKg ?? 0)
        .fold<double>(0, (max, value) => value > max ? value : max);
    final easy = sameMove.first.workingSets.every(
      (set) => (set.repsInReserve ?? 0) >= easyReserve,
    );
    if (hitTop(sameMove.first, range.maxTarget) && easy) {
      return current + loadStep;
    }
    final stalled =
        sameMove.length >= consecutive &&
        sameMove.take(consecutive).every((item) => !hitTarget(item));
    return stalled ? round(current * stallDrop) : current;
  }

  static bool _allowed(CalExercise exercise, CalisthenicsProfile profile) =>
      exercise.fitsGear(profile.gear) &&
      CalisthenicsScreening.exerciseBlockOf(exercise, profile) == null;

  static String? _progressionOf(
    String exerciseId,
    CalEntryKey key,
    CalisthenicsProfile profile,
  ) {
    final stage = CalisthenicsLibrary.stageOfExercise(exerciseId);
    final program = programOfKey(key);
    if (stage != null) {
      final cap = CalisthenicsSkillSlots.stageCapOf(
        stage.skillId,
        profile.latestResults,
      );
      final access = CalisthenicsScreening.accessOf(stage.skillId, profile);
      final next = stage.stage + 1;
      final max = access.maxStage;
      if (next > cap || (max != null && next > max) || access.hidden) {
        return null;
      }
      final nextStage = CalisthenicsLibrary.stageOf(stage.skillId, next);
      if (nextStage == null) return null;
      final target = CalisthenicsLibrary.exercise(nextStage.exerciseId);
      if (target == null || !_allowed(target, profile)) return null;
      return target.id;
    }
    final up = CalisthenicsLibrary.progressionOf(exerciseId);
    if (up == null || !_allowed(up, profile)) return null;
    final minLevel = up.minLevel;
    if (program != null &&
        minLevel != null &&
        minLevel.order > program.level.order) {
      return null;
    }
    if (profile.isTeen && _isWeighted(up)) return null;
    return up.id;
  }

  static String? _regressionOf(String exerciseId, CalisthenicsProfile profile) {
    final stage = CalisthenicsLibrary.stageOfExercise(exerciseId);
    if (stage != null && stage.stage > 1) {
      final previous = CalisthenicsLibrary.stageOf(
        stage.skillId,
        stage.stage - 1,
      );
      final target = previous == null
          ? null
          : CalisthenicsLibrary.exercise(previous.exerciseId);
      if (target != null && _allowed(target, profile)) return target.id;
    }
    final down = CalisthenicsLibrary.regressionOf(exerciseId);
    if (down == null || !_allowed(down, profile)) return null;
    return down.id;
  }

  static WorkoutEntryEntity _swapped(
    WorkoutEntryEntity entry,
    CalEntryKey key,
    String exerciseId,
    int sets,
    int target,
    Map<String, ExerciseCatalogEntry> catalog,
  ) {
    final exercise = CalisthenicsPlanMapper.exerciseOf(exerciseId, catalog);
    if (exercise == null) return entry;
    final stage = CalisthenicsLibrary.stageOfExercise(exerciseId);
    final range = rangeOf(key, exerciseId);
    final base = WorkoutEntryEntity.fromCatalog(
      exercise,
      id: key.idFor(exerciseId),
      section: entry.section,
      sets: sets,
      reps: target,
      restSeconds: stage?.rest ?? entry.restSeconds,
      repsInReserve: entry.repsInReserve,
    );
    return base.copyWith(
      trackingMode: range.unit.isDuration
          ? TrackingMode.duration
          : TrackingMode.reps,
      guidelines: [
        for (final cue in entry.guidelines)
          if (cue.label != null &&
              cue.label != 'Skill stage' &&
              cue.label != 'Swap' &&
              cue.label != 'Caution')
            cue,
        if (stage != null)
          ExerciseCueEntry(
            label: 'Skill stage',
            text:
                '${CalisthenicsLibrary.skill(stage.skillId)?.name ?? ''} · '
                'stage ${stage.stage} · advance when ${stage.advanceWhen}',
          ),
        ...exercise.guidelines,
      ],
    );
  }

  static WorkoutEntryEntity _withReadiness(
    WorkoutEntryEntity entry,
    WorkoutReadiness readiness,
    CalExercise exercise,
  ) {
    if (!readiness.isLow) return entry;
    final skill = exercise.category == CalCategory.skill;
    return entry.copyWith(
      targetSets: entry.targetSets > minSets
          ? entry.targetSets - 1
          : entry.targetSets,
      repsInReserve: entry.repsInReserve + (skill ? 2 : 1),
    );
  }
}
