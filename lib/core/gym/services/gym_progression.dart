import 'dart:math' as math;

import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_entry_key.dart';
import 'package:floww/core/gym/models/gym_exercise.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_catalog.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/services/session_dose.dart';
import 'package:floww/core/workout/services/training_rules.dart';

enum GymChange { none, load, reps, sets, regressed, firstExposure }

class GymDecision {
  const GymDecision({
    required this.sets,
    required this.reps,
    this.weightKg,
    this.change = GymChange.none,
    this.reason,
    this.exerciseId,
  });

  final int sets;
  final int reps;
  final double? weightKg;
  final GymChange change;
  final String? reason;
  final String? exerciseId;
}

class GymProgression {
  GymProgression._();

  static const int firstExposureSets = 2;
  static const int firstExposureReserve = 4;
  static const int painEase = 3;
  static const int painStop = 5;
  static const double painDrop = 0.9;
  static const double formDrop = 0.9;
  static const double thirdMissDrop = 0.95;
  static const int missesForSetDrop = 2;
  static const int missesForLoadDrop = 3;
  static const int maxReasons = 4;
  static const double plateStack = 5;
  static const double dumbbellStep = 2;
  static const double kettlebellStep = 4;
  static final RegExp _kgStep = RegExp(
    r'\+(\d+(?:\.\d+)?)(?:–(\d+(?:\.\d+)?))?\s*kg',
  );
  static const Map<String, String> weightedBase = {
    'GX-0037': 'GX-0036',
    'GX-0013': 'GX-0012',
  };
  static const int weightedLowReps = 8;
  static const int weightedHighReps = 12;
  static const double weightedLowShare = 0.05;
  static const double weightedHighShare = 0.10;
  static const double weightedStep = 2.5;
  static const int weightedMaxRpe = 8;
  static const int weightedStallSessions = 4;
  static const double weightedStallDrop = 0.9;
  static const Set<GymBlock> _loaded = {
    GymBlock.strength,
    GymBlock.accessory,
    GymBlock.core,
    GymBlock.grip,
  };

  static double incrementOf(GymExercise exercise) {
    final text = exercise.increment;
    final match = _kgStep.firstMatch(text);
    if (match != null) return double.parse(match.group(2) ?? match.group(1)!);
    final lower = text.toLowerCase();
    if (lower.contains('plate on the stack')) return plateStack;
    if (lower.contains('dumbbell')) return dumbbellStep;
    if (lower.contains('kettlebell')) return kettlebellStep;
    return 0;
  }

  static bool hasMicroPlates(GymExercise exercise) =>
      exercise.equipment.toLowerCase().contains('barbell');

  static int needed(CalLevel level) => level.isAtLeast(CalLevel.bi) ? 2 : 1;

  static bool isCountable(WorkoutSessionEntity session) =>
      session.isCompleted &&
      !session.programLabel.toLowerCase().contains('deload');

  static List<WorkoutEntryEntity> historyOf(
    List<WorkoutSessionEntity> sessions,
    String exerciseId,
  ) {
    final sorted = [
      for (final session in sessions)
        if (isCountable(session)) session,
    ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return [
      for (final session in sorted)
        for (final entry in session.exercises)
          if (entry.exerciseId == exerciseId &&
              !SessionDose.isExcludedFromProgression(entry.id) &&
              entry.workingSetCount > 0)
            entry,
    ];
  }

  static bool isClean(WorkoutEntryEntity entry) =>
      entry.workingSets.every((set) => set.form != SetForm.broke);

  static int painOf(WorkoutEntryEntity entry) => entry.workingSets.fold(
    0,
    (max, set) => math.max(max, set.painScore ?? 0),
  );

  static int valueOf(WorkoutEntryEntity entry, LoggedSetEntry set) =>
      entry.isTimed ? set.durationSeconds ?? 0 : set.reps;

  static bool hitTop(WorkoutEntryEntity entry, int top) =>
      entry.workingSetCount >= entry.targetSets &&
      isClean(entry) &&
      entry.workingSets.every((set) => valueOf(entry, set) >= top);

  static bool belowMin(WorkoutEntryEntity entry, int bottom) =>
      entry.workingSets.any((set) => valueOf(entry, set) < bottom);

  static int lowestOf(WorkoutEntryEntity entry) => entry.workingSets.fold(
    1 << 30,
    (low, set) => math.min(low, valueOf(entry, set)),
  );

  static double loadOf(WorkoutEntryEntity entry) =>
      entry.workingSets.fold(0, (max, set) => math.max(max, set.weightKg ?? 0));

  static GymDecision decide({
    required GymSessionRow row,
    required GymExercise exercise,
    required List<WorkoutEntryEntity> past,
    required CalLevel level,
    required int sets,
  }) {
    final bottom = row.unit.secondsOf(row.min);
    final top = row.unit.secondsOf(row.max);
    if (past.isEmpty) {
      return GymDecision(
        sets: math.min(sets, firstExposureSets),
        reps: bottom,
        change: GymChange.firstExposure,
        reason:
            'First time on ${exercise.name}: 2 easy sets, 4 reps in reserve.',
      );
    }
    final last = past.first;
    final load = loadOf(last);
    final loaded = load > 0;
    final pain = painOf(last);
    if (pain >= painStop) {
      final regression = exercise.regressionId;
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: loaded ? TrainingRules.roundLoad(load * painDrop) : null,
        change: GymChange.regressed,
        exerciseId: regression,
        reason:
            '${exercise.name} hurt last time ($pain/10): WAVE '
            '${regression == null ? 'dropped the load' : 'swapped to an easier version'}. '
            'If it still hurts after 48 h, see a physio.',
      );
    }
    if (pain >= painEase) {
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: loaded ? TrainingRules.roundLoad(load * painDrop) : null,
        change: GymChange.regressed,
        reason:
            '${exercise.name} flagged $pain/10 last time: 10% lighter today '
            'and stop if it bites.',
      );
    }
    final streak = past.take(needed(level)).toList();
    if (streak.length == needed(level) &&
        streak.every((entry) => hitTop(entry, top))) {
      final increment = incrementOf(exercise);
      if (!loaded || increment <= 0 || row.unit.isDuration) {
        return GymDecision(
          sets: sets,
          reps: top,
          weightKg: loaded ? load : null,
          change: GymChange.reps,
          reason:
              '${exercise.name}: top of the range, so make it harder: '
              '${exercise.increment.toLowerCase()}.',
        );
      }
      final step = TrainingRules.loadStepOf(
        load,
        increment,
        microPlates: hasMicroPlates(exercise),
      );
      if (step.addRep) {
        return GymDecision(
          sets: sets,
          reps: top + 1,
          weightKg: load,
          change: GymChange.reps,
          reason:
              '${exercise.name}: the next weight is more than a 5% jump, '
              'so add 1 rep per set first.',
        );
      }
      final next = TrainingRules.roundLoad(load + step.kg);
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: next,
        change: GymChange.load,
        reason:
            '${exercise.name}: top of the range on every set → '
            '${_kg(next)} kg, back to $bottom.',
      );
    }
    final brokeEarly = [
      for (final entry in past.take(missesForSetDrop))
        if (!isClean(entry) && belowMin(entry, bottom)) entry,
    ];
    if (brokeEarly.length >= missesForSetDrop && loaded) {
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: TrainingRules.roundLoad(load * formDrop),
        change: GymChange.regressed,
        reason: '${exercise.name}: form broke early twice, so 10% lighter.',
      );
    }
    var misses = 0;
    for (final entry in past) {
      if (!belowMin(entry, bottom) || !isClean(entry)) break;
      misses++;
    }
    if (misses >= missesForLoadDrop && loaded) {
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: TrainingRules.roundLoad(load * thirdMissDrop),
        change: GymChange.regressed,
        reason: '${exercise.name}: third miss below the range, so 5% lighter.',
      );
    }
    if (misses >= missesForSetDrop) {
      return GymDecision(
        sets: math.max(TrainingRules.minSets, sets - 1),
        reps: bottom,
        weightKg: loaded ? load : null,
        change: GymChange.sets,
        reason:
            '${exercise.name}: under the range twice, so one set fewer '
            'this week and retry.',
      );
    }
    final reps = belowMin(last, bottom)
        ? bottom
        : math.min(top, lowestOf(last) + (row.unit.isDuration ? 5 : 1));
    return GymDecision(
      sets: sets,
      reps: reps,
      weightKg: loaded ? load : null,
      change: reps > bottom ? GymChange.reps : GymChange.none,
    );
  }

  static const int plateauDays = 21;
  static const int plateauRepShift = 3;

  static double? e1rmOf(WorkoutEntryEntity entry) {
    double? best;
    for (final set in entry.workingSets) {
      final load = set.weightKg;
      if (load == null) continue;
      final value = TrainingRules.e1rmOf(
        load,
        set.reps,
        rpe: rpeOf(set)?.toDouble(),
      );
      if (value != null && (best == null || value > best)) best = value;
    }
    return best;
  }

  static bool plateaued(List<WorkoutEntryEntity> past, DateTime today) {
    final dated = [
      for (final entry in past)
        if (entry.sets.isNotEmpty && e1rmOf(entry) != null) entry,
    ];
    if (dated.isEmpty) return false;
    final cutoff = today.subtract(const Duration(days: plateauDays));
    final recent = [
      for (final entry in dated)
        if (!entry.sets.first.loggedAt.isBefore(cutoff)) e1rmOf(entry)!,
    ];
    final before = [
      for (final entry in dated)
        if (entry.sets.first.loggedAt.isBefore(cutoff)) e1rmOf(entry)!,
    ];
    if (recent.isEmpty || before.isEmpty) return false;
    return recent.reduce(math.max) <= before.reduce(math.max);
  }

  static int? rpeOf(LoggedSetEntry set) {
    final reserve = set.repsInReserve;
    return reserve == null ? null : 10 - reserve;
  }

  static GymDecision? weightedDecision({
    required GymSessionRow row,
    required GymExercise exercise,
    required List<WorkoutEntryEntity> past,
    required List<WorkoutEntryEntity> basePast,
    required double? bodyweightKg,
    required int sets,
  }) {
    if (!weightedBase.containsKey(exercise.id)) return null;
    final bottom = row.min;
    final top = row.max;
    if (past.isEmpty) {
      final bodyweight = bodyweightKg;
      final best = basePast.isEmpty
          ? 0
          : basePast.map(lowestOf).reduce(math.max);
      if (bodyweight == null || best < weightedLowReps) {
        return GymDecision(
          sets: sets,
          reps: bottom,
          change: GymChange.firstExposure,
          reason:
              '${exercise.name} waits until you own 8 strict bodyweight reps; '
              'keep the bodyweight version for now.',
          exerciseId: weightedBase[exercise.id],
        );
      }
      final share = best >= weightedHighReps
          ? weightedHighShare
          : weightedLowShare;
      final load = TrainingRules.roundLoad(bodyweight * share);
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: load,
        change: GymChange.firstExposure,
        reason:
            '${exercise.name}: $best strict reps → start at +${_kg(load)} kg '
            '(${(share * 100).round()}% of bodyweight).',
      );
    }
    final last = past.first;
    final load = loadOf(last);
    final easy = last.workingSets.every((set) {
      final rpe = rpeOf(set);
      return rpe == null || rpe <= weightedMaxRpe;
    });
    if (hitTop(last, top) && easy) {
      final next = TrainingRules.roundLoad(load + weightedStep);
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: next,
        change: GymChange.load,
        reason:
            '${exercise.name}: every set at the top at RPE 8 or less → '
            '+${_kg(weightedStep)} kg.',
      );
    }
    final window = past.take(weightedStallSessions).toList();
    final stalled =
        window.length == weightedStallSessions &&
        window.every((entry) => loadOf(entry) == load && !hitTop(entry, top));
    if (stalled && load > 0) {
      final next = TrainingRules.roundLoad(load * weightedStallDrop);
      return GymDecision(
        sets: sets,
        reps: bottom,
        weightKg: next,
        change: GymChange.regressed,
        reason:
            '${exercise.name}: no progress for 2 weeks → 10% lighter at '
            '${_kg(next)} kg, then build again.',
      );
    }
    return GymDecision(
      sets: sets,
      reps: belowMin(last, bottom) ? bottom : math.min(top, lowestOf(last) + 1),
      weightKg: load,
    );
  }

  static DateTime? lastSessionDate(
    List<WorkoutSessionEntity> history,
    DateTime before,
  ) {
    DateTime? last;
    for (final session in history) {
      if (!session.isCompleted || !session.startedAt.isBefore(before)) continue;
      if (!GymPlanMapper.isEntries(session.exercises) &&
          !session.exercises.any(
            (entry) => GymEntryKey.parse(entry.id) != null,
          )) {
        continue;
      }
      if (last == null || session.startedAt.isAfter(last)) {
        last = session.startedAt;
      }
    }
    return last;
  }

  static WorkoutPlanEntity adapt(
    WorkoutPlanEntity plan, {
    required List<WorkoutSessionEntity> history,
    required GymProfile profile,
    bool calibrationDrop = false,
  }) {
    final reasons = <String>[
      if (calibrationDrop) TrainingRules.calibrationNote,
    ];
    final last = lastSessionDate(history, plan.date);
    final daysOff = last == null
        ? 0
        : plan.date
              .difference(DateTime(last.year, last.month, last.day))
              .inDays;
    final back = TrainingRules.returnDoseOf(daysOff);
    if (back.isBreak) {
      reasons.add(
        'Welcome back after $daysOff days off. '
                '${back.changesDose ? '${((1 - back.loadShare) * 100).round()}% lighter at ${(back.volumeShare * 100).round()}% of the sets this week. ' : 'Same loads today; take it at STEADY. '}'
                '${back.reestimate ? 'Your e1RM is re-estimated after week 2.' : ''}'
            .trim(),
      );
    }
    final exercises = <WorkoutEntryEntity>[];
    for (final entry in plan.exercises) {
      final key = GymEntryKey.parse(entry.id);
      final row = key == null ? null : GymPlanMapper.rowOf(key);
      final exercise = GymLibrary.exercise(entry.exerciseId);
      if (key == null ||
          row == null ||
          exercise == null ||
          plan.isDeload ||
          row.isPrehab ||
          !_loaded.contains(row.block)) {
        exercises.add(entry);
        continue;
      }
      final past = historyOf(history, entry.exerciseId);
      final baseId = weightedBase[entry.exerciseId];
      final decision =
          weightedDecision(
            row: row,
            exercise: exercise,
            past: past,
            basePast: baseId == null ? const [] : historyOf(history, baseId),
            bodyweightKg: profile.bodyweightKg,
            sets: entry.targetSets,
          ) ??
          decide(
            row: row,
            exercise: exercise,
            past: past,
            level: profile.level,
            sets: entry.targetSets,
          );
      if (decision.reason != null && decision.change != GymChange.none) {
        reasons.add(decision.reason!);
      }
      final plateau =
          row.isMainLift &&
          decision.change == GymChange.none &&
          plateaued(past, plan.date);
      if (plateau) {
        reasons.add(
          '${exercise.name}: no e1RM gain for 3 weeks, so WAVE moves it to '
          '${row.min + plateauRepShift}–${row.max + plateauRepShift} reps for '
          'the next 4 weeks. Ask WAVE for a variation if you prefer.',
        );
      }
      var next = entry;
      final swapId = decision.exerciseId;
      final swapped = swapId == null ? null : GymCatalog.entryOf(swapId);
      if (swapped != null) {
        next = WorkoutEntryEntity.fromCatalog(
          swapped,
          id: GymEntryKey(
            programCode: key.programCode,
            day: key.day,
            week: key.week,
            kind: key.kind,
            seq: key.seq,
          ).idFor(swapped.id),
          section: entry.section,
          sets: entry.targetSets,
          reps: entry.targetReps,
          restSeconds: entry.restSeconds,
          repsInReserve: entry.repsInReserve,
        ).copyWith(guidelines: entry.guidelines);
      }
      final weight = decision.weightKg;
      final calibrationShare = calibrationDrop
          ? TrainingRules.calibrationLoadShare
          : 1.0;
      final scaledWeight = weight == null
          ? null
          : TrainingRules.roundLoad(weight * back.loadShare * calibrationShare);
      next = next.copyWith(
        targetSets: back.volumeShare < 1
            ? SessionDose.scaled(decision.sets, back.volumeShare)
            : decision.sets,
        targetReps: plateau ? decision.reps + plateauRepShift : decision.reps,
        repsInReserve: decision.change == GymChange.firstExposure
            ? firstExposureReserve
            : null,
        targetWeightKg: swapped == null ? scaledWeight : null,
      );
      exercises.add(next);
    }
    return plan.copyWith(
      exercises: exercises,
      isAdapted: true,
      insight: reasons.isEmpty
          ? plan.insight
          : '${plan.insight}\n\n${reasons.take(maxReasons).join('\n')}',
    );
  }

  static String _kg(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';
}
