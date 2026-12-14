import 'dart:math' as math;

import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/gym/models/gym_period_week.dart';
import 'package:floww/core/gym/models/gym_plan.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_routine.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_pathways.dart';
import 'package:floww/core/gym/services/gym_volume.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/workout/services/training_rules.dart';

class GymSessionBuilder {
  GymSessionBuilder._();

  static const int heavyRestBonus = 30;
  static const int olderRest = 120;
  static const String deloadEffort = 'RIR 4';
  static const double trimmedRaise = 2;
  static const double trimmedCooldown = 1.5;
  static final RegExp _perSide = RegExp(r'/side|\beach\b');
  static const String _steps = 'steps';
  static final RegExp _rampLift = RegExp(
    r'^(First|Second) main lift (?:at )?(.+)$',
  );
  static const List<String> _rampOrder = ['First', 'Second'];
  static const Set<GymPattern> _olderRestPatterns = {
    GymPattern.push,
    GymPattern.pull,
    GymPattern.legs,
  };

  static GymProgramDay? dayFor(
    GymProgram program, {
    required String name,
    required int index,
  }) {
    for (final day in program.days) {
      if (day.name == name) return day;
    }
    final training = program.trainingDays;
    if (index < 0 || training.isEmpty) return null;
    return training[index % training.length];
  }

  static int budgetFor(GymProgram program, GymProfile profile) {
    final chosen = profile.sessionMinutes;
    if (chosen == null || chosen <= 0) return program.budgetMinutes;
    return math.min(chosen, program.budgetMinutes);
  }

  static int restFor(
    GymSessionRow row,
    GymPeriodWeek period,
    GymProfile profile,
  ) {
    var rest = row.rest;
    if (period.isHeavy && row.isMainLift) rest += heavyRestBonus;
    if (profile.isOlder &&
        row.block == GymBlock.strength &&
        _olderRestPatterns.contains(row.pattern)) {
      rest = math.max(rest, olderRest);
    }
    return rest;
  }

  static GymPlannedItem? itemOf(
    GymSessionRow row, {
    required int seq,
    required int week,
    required GymPeriodWeek period,
    required GymProfile profile,
    required List<String> notes,
  }) {
    if (GymScreening.dropsRow(row, profile)) {
      notes.add(
        '${row.name} is out for now: power work waits while that '
        'area is protected.',
      );
      return null;
    }
    var exerciseId = row.exerciseId;
    final reasons = <String>[];
    final swap = GymScreening.swapOf(exerciseId, profile);
    if (swap != null) {
      exerciseId = swap.exerciseId;
      reasons.add(swap.reason);
    }
    final held = GymScreening.heldTagsOf(profile);
    var tags = row.tags;
    if (swap != null) {
      final swapped = GymLibrary.exercise(exerciseId);
      tags = [
        for (final tag in row.tags)
          if (swapped?.tags.contains(tag) ?? false) tag,
      ];
    }
    if (tags.any(held.contains)) {
      final gentler = GymScreening.gentlerOf(exerciseId, held);
      if (gentler == null) {
        notes.add('${row.name} waits while that joint settles.');
        return null;
      }
      exerciseId = gentler;
      reasons.add('joint-friendly option');
      tags = [
        for (final tag in tags)
          if (!held.contains(tag)) tag,
      ];
    }
    final equipment = GymScreening.equipmentSwapOf(exerciseId, profile.gymType);
    if (equipment != null) {
      exerciseId = equipment.exerciseId;
      reasons.add(equipment.reason);
    }
    final exercise = GymLibrary.exercise(exerciseId);
    if (exercise == null) return null;
    final sets = TrainingRules.setsFor(
      row.sets,
      period.multiplier,
      isMainLift: row.isMainLift,
      isPrehab: row.isPrehab,
    );
    final swapped = exerciseId != row.exerciseId;
    return GymPlannedItem(
      programId: row.programId,
      day: row.day,
      week: week,
      kind: GymItemKind.main,
      seq: seq,
      exerciseId: exerciseId,
      name: exercise.name,
      sets: sets,
      min: row.min,
      max: row.max,
      unit: row.unit,
      rest: restFor(row, period, profile),
      minutes: row.estMinutes * sets / row.sets,
      block: row.block,
      pattern: row.pattern,
      effort: period.isDeload && !row.isPrehab ? deloadEffort : row.effort,
      loadGuide: row.loadGuide,
      rule: row.rule,
      muscle: row.muscle,
      tags: tags,
      isMainLift: row.isMainLift,
      defaultExerciseId: swapped ? row.exerciseId : null,
      swapReason: swapped ? reasons.join(', ') : null,
      caution: exercise.caution,
    );
  }

  static GymUnit unitOf(String dose, CalDose parsed) {
    final perSide = _perSide.hasMatch(dose);
    if (parsed.isTimed) {
      return perSide ? GymUnit.secondsPerSide : GymUnit.seconds;
    }
    if (dose.contains(_steps)) return GymUnit.stepsPerSide;
    return perSide ? GymUnit.repsPerSide : GymUnit.reps;
  }

  static String rampNameOf(GymDrill drill, List<String> lifts) {
    if (!drill.isRampUp) return drill.name;
    final match = _rampLift.firstMatch(drill.name);
    if (match == null) return drill.name;
    final index = _rampOrder.indexOf(match.group(1)!);
    if (index < 0 || index >= lifts.length) return drill.name;
    return '${lifts[index]} (${match.group(2)})';
  }

  static GymPlannedItem drillItemOf(
    GymDrill drill, {
    required GymProgram program,
    required GymProgramDay day,
    required int week,
    required GymItemKind kind,
    required int seq,
    String? name,
  }) {
    final dose = CalDose.parse(drill.dose);
    return GymPlannedItem(
      programId: program.id,
      day: day.index,
      week: week,
      kind: kind,
      seq: seq,
      exerciseId: drill.id,
      name: name ?? drill.name,
      sets: dose.sets,
      min: dose.value,
      max: dose.value,
      unit: unitOf(drill.dose, dose),
      rest: 0,
      minutes: drill.minutes,
      dose: drill.dose,
      purpose: drill.purpose,
      effort: drill.block,
    );
  }

  static GymPlannedSession build({
    required GymProgram program,
    required GymProgramDay day,
    required int week,
    required GymProfile profile,
  }) {
    final period = GymLibrary.periodWeekOf(program.id, week);
    final notes = <String>[
      'Week $week · ${period.phase}: ${period.note}',
      if (period.isDeload)
        'Deload week: about ${(period.multiplier * 100).round()}% of the sets '
            'at the same loads. Just recover.',
      if (period.isTest)
        'Test week: retest your gates on a FLOW or STEADY day.',
      ...profile.conditionNotes,
    ];
    final mains = <GymPlannedItem>[];
    final rows = GymLibrary.rowsOf(program.id, day.index);
    final boosted = period.isDeload || period.isTest
        ? const <String>{}
        : GymVolume.boostedRowsOf(program, profile.targetMuscles);
    final boostedNames = <String>[];
    for (var index = 0; index < rows.length; index++) {
      final item = itemOf(
        rows[index],
        seq: index,
        week: week,
        period: period,
        profile: profile,
        notes: notes,
      );
      if (item == null) continue;
      if (boosted.contains(GymVolume.rowKeyOf(day.index, index))) {
        mains.add(item.copyWith(sets: item.sets + 1));
        boostedNames.add(item.name);
      } else {
        mains.add(item);
      }
    }
    if (boostedNames.isNotEmpty) {
      notes.add(
        'Focus muscles: +1 set on ${boostedNames.join(' and ')}, inside your '
        'weekly range.',
      );
    }
    if (week == GymPathways.checkInWeek) {
      final splitNote = GymPathways.splitNote(profile.split);
      if (splitNote != null) notes.add(splitNote);
    }
    final swaps = [
      for (final item in mains)
        if (item.swapReason != null) item,
    ];
    if (swaps.isNotEmpty) {
      notes.add(
        'Swaps today: ${swaps.map((item) => '${GymLibrary.exercise(item.defaultExerciseId!)?.name} → ${item.name}').join('; ')}.',
      );
    }
    final lifts = [
      for (final item in mains)
        if (item.isMainLift) item.name,
    ];
    var warmUps = <GymPlannedItem>[];
    var coolDowns = <GymPlannedItem>[];
    for (final step in GymLibrary.routineOf(program.id, day.index)) {
      final drill = GymLibrary.drill(step.drillId);
      if (drill == null) continue;
      final kind = step.isWarmUp ? GymItemKind.warmUp : GymItemKind.coolDown;
      final list = step.isWarmUp ? warmUps : coolDowns;
      list.add(
        drillItemOf(
          drill,
          program: program,
          day: day,
          week: week,
          kind: kind,
          seq: list.length,
          name: rampNameOf(drill, lifts),
        ),
      );
    }
    final budget = budgetFor(program, profile);
    final fitted = _fit(
      mains: mains,
      warmUps: warmUps,
      coolDowns: coolDowns,
      budget: budget,
      notes: notes,
      floor: day.floorMinutes,
    );
    warmUps = fitted.$2;
    coolDowns = fitted.$3;
    final items = [...warmUps, ...fitted.$1, ...coolDowns];
    return GymPlannedSession(
      program: program,
      day: day,
      period: period,
      items: items,
      minutes: _minutesOf(items).ceil(),
      budget: budget,
      notes: notes,
      floorMinutes: day.floorMinutes,
    );
  }

  static double _minutesOf(List<GymPlannedItem> items) =>
      items.fold(0, (sum, item) => sum + item.minutes);

  static (List<GymPlannedItem>, List<GymPlannedItem>, List<GymPlannedItem>)
  _fit({
    required List<GymPlannedItem> mains,
    required List<GymPlannedItem> warmUps,
    required List<GymPlannedItem> coolDowns,
    required int budget,
    required List<String> notes,
    double? floor,
  }) {
    final main = [...mains];
    var warm = [...warmUps];
    var cool = [...coolDowns];
    double total() => _minutesOf([...warm, ...main, ...cool]);
    if (total() <= budget) return (main, warm, cool);
    final trimmed = <String>[];
    for (final block in const [GymBlock.accessory, GymBlock.core]) {
      while (total() > budget) {
        final index = main.lastIndexWhere((item) => item.block == block);
        if (index < 0) break;
        trimmed.add(main[index].name);
        main.removeAt(index);
      }
    }
    if (total() > budget) {
      final raiseDose = '${trimmedRaise.round()} min';
      final raise = CalDose.parse(raiseDose);
      warm = [
        for (final item in warm)
          if (item.exerciseId.startsWith('GW-${GymDrill.generalRaise}-'))
            GymPlannedItem(
              programId: item.programId,
              day: item.day,
              week: item.week,
              kind: item.kind,
              seq: item.seq,
              exerciseId: item.exerciseId,
              name: item.name,
              sets: raise.sets,
              min: raise.value,
              max: raise.value,
              unit: unitOf(raiseDose, raise),
              rest: 0,
              minutes: math.min(item.minutes, trimmedRaise),
              dose: raiseDose,
              purpose: item.purpose,
              effort: item.effort,
            )
          else
            item,
      ];
      trimmed.add('a shorter general warm-up');
    }
    if (total() > budget) {
      cool = [
        for (final item in cool)
          if (item.exerciseId.startsWith('GW-${GymDrill.breathingWalk}-')) item,
      ];
      if (_minutesOf(cool) > trimmedCooldown) cool = cool.take(1).toList();
      trimmed.add('a 1.5-min cooldown');
    }
    if (trimmed.isNotEmpty) {
      notes.add('To fit $budget min, WAVE trimmed ${trimmed.join(', ')}.');
    }
    if (total() > budget) {
      final minimum = math.max(floor ?? 0, total()).ceil();
      notes.add(
        "This day can't safely go under $minimum min (joint prep, ramp-up "
        'sets, prehab and main lifts). On busy days use the 15-min version.',
      );
    }
    return (main, warm, cool);
  }
}
