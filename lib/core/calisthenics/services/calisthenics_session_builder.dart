import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_schedule.dart';
import 'package:floww/core/calisthenics/models/cal_session_row.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';
import 'package:floww/core/calisthenics/services/calisthenics_screening.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';

class CalisthenicsSessionBuilder {
  CalisthenicsSessionBuilder._();

  static const String breathBlock = 'C-BREATH';
  static const String stepUpId = 'EX-0106';
  static const int olderRest = 120;
  static const int olderRaiseMinutes = 5;
  static const int timedDefault = 10;
  static const int minutesDefault = 20;
  static const int repsDefault = 5;
  static const int secondsPerRep = 4;
  static const int maxRegressions = 6;

  static const CalDrill olderRaise = CalDrill(
    id: 'cal-wu-extra-easy-movement',
    name: 'Extra easy movement before the standard warm-up',
    purpose: 'Slower tissue warm-up (age 50+)',
  );

  static const String freshNote =
      'Session order: Prehab → Power → Skill → strength and core. Skill work '
      'comes early while you are fresh; stop each set before your form breaks.';

  static const String testNote =
      'Test fresh, strict form, full range. If a joint hurts, stop: that gate '
      'is "not yet".';

  static int _rank(CalBlock? block) => switch (block) {
    CalBlock.prehab => 0,
    CalBlock.power => 1,
    CalBlock.skill => 2,
    CalBlock.conditioning || CalBlock.mobility => 4,
    _ => 3,
  };

  static double estimateMinutes(CalPlannedItem item) {
    if (!item.isMain) return item.minutes;
    final average = (item.min + item.max) / 2;
    final perSet = switch (item.unit) {
      CalUnit.seconds ||
      CalUnit.secondsPerSide => average == 0 ? timedDefault : average,
      CalUnit.minutes =>
        (average == 0 ? minutesDefault : average) * Duration.secondsPerMinute,
      _ => (average == 0 ? repsDefault : average) * secondsPerRep,
    };
    final sides = item.unit.isPerSide ? 2 : 1;
    final seconds = item.sets * (perSet * sides + item.rest);
    return seconds / Duration.secondsPerMinute;
  }

  static int minutesOf(List<CalPlannedItem> items) =>
      items.fold<double>(0, (sum, item) => sum + estimateMinutes(item)).round();

  static CalProgramDay? dayFor(CalProgram program, {String? name, int? index}) {
    final days = CalisthenicsLibrary.trainingDaysOf(program.id);
    for (final day in days) {
      if (day.name == name || day.label == name) return day;
    }
    if (index == null || days.isEmpty) return null;
    return days[index % days.length];
  }

  static DateTime _today() => DateTime.now();

  static const double _boostFloor = 1.1;

  static const int heavyRestBonus = 30;

  static int? restFor(
    int rest, {
    required bool older,
    required bool heavyMainLift,
  }) {
    var value = rest;
    if (older && value < olderRest) value = olderRest;
    if (heavyMainLift) value += heavyRestBonus;
    return value == rest ? null : value;
  }

  static int scaledSets(
    int sets,
    double multiplier, {
    required bool isPrehab,
    required bool isMainLift,
  }) {
    if (multiplier < 1) {
      if (isPrehab) return sets;
      final scaled = (sets * multiplier).round();
      return scaled < 1 ? 1 : scaled;
    }
    if (multiplier >= _boostFloor && isMainLift) return sets + 1;
    return sets;
  }

  static CalPeriodWeek _dosed(
    CalPeriodWeek period,
    int week,
    CalisthenicsProfile profile,
  ) {
    final multiplier = profile.startDose.multiplierFor(
      week,
      _today(),
      period.multiplier,
    );
    if (multiplier == period.multiplier) return period;
    return CalPeriodWeek(
      programId: period.programId,
      week: period.week,
      phase: period.phase,
      multiplier: multiplier,
      effectiveSets: period.effectiveSets,
      effort: period.effort,
      note: period.note,
    );
  }

  static CalPlannedSession build({
    required CalProgram program,
    required CalProgramDay day,
    required int week,
    required CalisthenicsProfile profile,
    CalProgram? addOn,
  }) {
    final period = _dosed(
      CalisthenicsLibrary.periodWeekOf(program.id, week),
      week,
      profile,
    );
    final restricted = CalisthenicsScreening.isRestricted(profile);
    final notes = <String>[
      if (period.multiplier < 1 && profile.startDose.appliesTo(week, _today()))
        'Week $week runs at ${period.percent}% while WAVE learns you.',
    ];
    final swaps = <String>[];
    final locks = <String>{};
    final mains = restricted
        ? _restrictedRows(program, day, week, period)
        : _mainItems(program, day, week, period, profile, swaps, locks);
    final items = <CalPlannedItem>[
      ..._warmUp(program, day, week, profile),
      ...mains,
    ];
    final calendar = CalisthenicsLibrary.calendarOf(program.id, day.index);
    var budget = calendar?.budgetMinutes;
    final addOnDay = addOn == null ? null : _addOnDayOf(addOn, day);
    if (addOn != null && addOnDay != null && !restricted) {
      final addOnWeek = week.clamp(1, addOn.weeks);
      final addOnPeriod = CalisthenicsLibrary.periodWeekOf(addOn.id, addOnWeek);
      items
        ..addAll(_routine(addOn, addOnDay, addOnWeek, CalItemKind.warmUp))
        ..addAll(
          _mainItems(
            addOn,
            addOnDay,
            addOnWeek,
            addOnPeriod,
            profile,
            swaps,
            locks,
          ),
        );
      final addOnBudget = CalisthenicsLibrary.calendarOf(
        addOn.id,
        addOnDay.index,
      )?.budgetMinutes;
      if (budget != null && addOnBudget != null) budget += addOnBudget;
      notes.add(
        'Stacked day: ${CalisthenicsCopy.programName(program)} → '
        '${CalisthenicsCopy.programName(addOn)} → one combined '
        'cooldown.',
      );
    }
    items.addAll(
      _coolDown(
        program,
        day,
        week,
        addOn: addOnDay == null ? null : addOn,
        addOnDay: addOnDay,
      ),
    );
    final userBudget = budgetFor(profile, week, calendarBudget: budget);
    final fitted = userBudget == null ? items : fitBudget(items, userBudget);
    final over = userBudget != null && minutesOf(fitted) > userBudget;
    if (userBudget != null && minutesOf(items) > userBudget) {
      notes.add(
        over
            ? 'This day needs about ${minutesOf(fitted)} min even after trimming '
                  'accessories, core, the raise and the cooldown. On busy days, '
                  'start the 15-min version instead.'
            : 'Trimmed to fit your $userBudget min: accessory and core sets go '
                  'first, then a shorter raise and cooldown. Skill and main '
                  'lifts stay.',
      );
    }
    notes.insertAll(0, _weekNotes(program, period, fitted, restricted));
    if (swaps.isNotEmpty) notes.add(swaps.join('\n'));
    notes.addAll(locks);
    notes.addAll(_adaptationNotes(profile, fitted));
    final pending = CalisthenicsScreening.pendingOf(profile);
    if (pending.isNotEmpty) {
      notes.add(
        'Screening pending (${pending.map((s) => s.id).join(', ')}): skill '
        'tracks that need these tests stay on their safe alternative until '
        'you complete them in the Calisthenics hub.',
      );
    }
    return CalPlannedSession(
      program: program,
      day: day,
      week: period,
      items: fitted,
      notes: notes,
      minutes: minutesOf(fitted),
      budgetMinutes: userBudget ?? budget ?? program.maxMinutes,
      addOn: addOnDay == null ? null : addOn,
      isRestricted: restricted,
    );
  }

  static CalProgramDay? _addOnDayOf(CalProgram addOn, CalProgramDay day) {
    for (final item in CalisthenicsLibrary.trainingDaysOf(addOn.id)) {
      if (item.weekday == day.weekday) return item;
    }
    return null;
  }

  static List<String> _weekNotes(
    CalProgram program,
    CalPeriodWeek period,
    List<CalPlannedItem> items,
    bool restricted,
  ) {
    final level = program.level;
    final next = level.next;
    return [
      if (restricted)
        'Health readiness (S0): get medical clearance first. Until then '
            'WAVE only shows walking, mobility and gentle prep work.',
      'Week ${period.week} of ${program.weeks} — ${period.phase} '
          '(${period.effort}, ${period.percent}% volume). ${period.note}',
      if (items.any((item) => item.block?.isFresh == true)) freshNote,
      if (period.isTest)
        next == null
            ? 'Test week: retest the Advanced gates, then rotate your primary '
                  'and secondary skills for the next block. $testNote'
            : 'Test week: retest the ${next.title} gates at the end of the '
                  'week in the Calisthenics hub. Clear '
                  '${CalisthenicsPlacement.scoreOf(next, const {}).needed} of '
                  '${CalisthenicsPlacement.gatesOf(next).length} to move on. '
                  '$testNote',
    ];
  }

  static List<String> _adaptationNotes(
    CalisthenicsProfile profile,
    List<CalPlannedItem> items,
  ) {
    return [
      if (profile.isOlder)
        'Age 50+: 5 extra minutes of easy movement, 2 min rest on hard sets, '
            'step-ups instead of jumps.',
      if (profile.limitsEffort)
        'Blood pressure: every set at or below 8/10 effort, breathe through '
            'every rep, no max tests.',
      if (profile.isHeavy || profile.hasKneePain)
        'Jumps and landing drills are swapped for step-ups and tempo squats.',
      if (profile.isPregnant)
        'Pregnancy / postpartum: follow your clinician; RPE 6–7 at most, no '
            'inversion, hollow or dragon-flag work.',
      ...profile.screening.sessionNotes,
      if (CalisthenicsScreening.isHypermobile(profile))
        'Hypermobile track: shorter holds, no end-range positions, extra '
            'stability work.',
      if (items.any((item) => item.equipmentNeeded))
        'Equipment needed for some moves — use a sturdy table for rows, a '
            'towel over a door or playground bars until you have a pull-up bar.',
    ];
  }

  static List<CalPlannedItem> _restrictedRows(
    CalProgram program,
    CalProgramDay day,
    int week,
    CalPeriodWeek period,
  ) {
    final optional = [
      for (final item in CalisthenicsLibrary.daysOf(program.id))
        if (item.isOptional) item,
    ];
    final rows = <CalSessionRow>[
      for (final row in CalisthenicsLibrary.rowsOf(program.id, day.index, week))
        if (row.block == CalBlock.prehab) row,
      if (optional.isNotEmpty)
        ...CalisthenicsLibrary.rowsOf(program.id, optional.first.index, week),
    ];
    return [
      for (var index = 0; index < rows.length; index++)
        _itemOfRow(
          rows[index],
          program,
          day.index,
          week,
          index,
          period,
          sets: rows[index].sets,
        ),
    ];
  }

  static CalPlannedItem _itemOfRow(
    CalSessionRow row,
    CalProgram program,
    int day,
    int week,
    int index,
    CalPeriodWeek period, {
    required int sets,
    CalExercise? exercise,
    CalSlotChoice? choice,
    String? swapReason,
    bool equipmentNeeded = false,
    int? rest,
    int? max,
  }) {
    final target = exercise ?? CalisthenicsLibrary.exercise(row.exerciseId);
    final minValue = choice?.min ?? row.minValue;
    final maxValue = max ?? choice?.max ?? row.maxValue;
    final effort = program.isTemplate && period.effort.isNotEmpty
        ? '${period.effort} this week · ${row.effort}'
        : row.effort;
    return CalPlannedItem(
      kind: CalItemKind.main,
      programId: program.id,
      day: day,
      week: program.isTemplate ? 0 : week,
      seq: index,
      exerciseId: target?.id ?? row.exerciseId,
      name: choice?.name ?? target?.name ?? row.name,
      sets: sets,
      min: minValue,
      max: maxValue < minValue ? minValue : maxValue,
      unit: choice?.unit ?? row.unit,
      rest: rest ?? choice?.rest ?? row.rest,
      block: row.block,
      pattern: row.pattern,
      effort: effort,
      note: [row.note, ?choice?.note].where((t) => t.isNotEmpty).join(' '),
      caution: target?.caution ?? '',
      tags: choice?.tags ?? row.tags,
      slot: row.slot,
      skillId: choice?.skillId ?? target?.skillId,
      stage: choice?.stage ?? target?.stage,
      defaultExerciseId: row.exerciseId,
      equipmentNeeded: equipmentNeeded,
      swapReason: swapReason,
    );
  }

  static CalExercise? _resolve(
    CalExercise start,
    bool Function(CalExercise exercise) needsSwap,
  ) {
    var current = start;
    for (var step = 0; step < maxRegressions; step++) {
      if (!needsSwap(current)) return current;
      final next = CalisthenicsLibrary.regressionOf(current.id);
      if (next == null) return null;
      current = next;
    }
    return needsSwap(current) ? null : current;
  }

  static bool _isJump(CalExercise exercise) =>
      exercise.subPattern == 'Power / plyometric' &&
      exercise.category == CalCategory.legs;

  static List<CalPlannedItem> _mainItems(
    CalProgram program,
    CalProgramDay day,
    int week,
    CalPeriodWeek period,
    CalisthenicsProfile profile,
    List<String> swaps,
    Set<String> locks,
  ) {
    final rows = CalisthenicsLibrary.rowsOf(program.id, day.index, week);
    final mainLifts = {
      for (var index = 0; index < rows.length; index++)
        if (CalisthenicsLibrary.isMainLift(rows[index])) index,
    };
    final choices = CalisthenicsSkillSlots.planWeek(program, week, profile);
    final items = <CalPlannedItem>[];
    final used = <String>{};
    final hypermobile = CalisthenicsScreening.isHypermobile(profile);
    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final choice = choices[CalisthenicsSkillSlots.rowKey(day.index, index)];
      if (choice != null && choice.isDropped) {
        if (choice.note != null) locks.add('${row.name}: ${choice.note}');
        continue;
      }
      final lockNote = choice?.note;
      if (choice != null && choice.isLock && lockNote != null) {
        locks.add('${row.name}: $lockNote');
      }
      var exercise = CalisthenicsLibrary.exercise(
        choice?.exerciseId ?? row.exerciseId,
      );
      if (exercise == null) continue;
      String? reason = choice?.isSwap == true ? 'Skill slot' : null;
      final original = exercise;

      if ((profile.isOlder ||
              profile.isHeavy ||
              profile.hasKneePain ||
              CalisthenicsScreening.failsLanding(profile) ||
              profile.screening.hasOsteoporosis) &&
          _isJump(exercise)) {
        exercise = CalisthenicsLibrary.exercise(stepUpId) ?? exercise;
      }
      if (CalisthenicsScreening.needsBoneSwap(exercise, profile)) {
        final safe = CalisthenicsLibrary.exercise(
          CalisthenicsScreening.osteoporosisSwapId,
        );
        if (safe != null) {
          locks.add('${exercise.name} → ${safe.name} (bone density).');
          exercise = safe;
        }
      }
      final blocked = CalisthenicsScreening.exerciseBlockOf(exercise, profile);
      if (blocked != null) {
        final safe = _resolve(
          exercise,
          (item) =>
              CalisthenicsScreening.exerciseBlockOf(item, profile) != null,
        );
        if (safe == null) {
          locks.add('${exercise.name} skipped until screen $blocked passes.');
          continue;
        }
        locks.add('${exercise.name} → ${safe.name} until $blocked passes.');
        exercise = safe;
      }
      var equipmentNeeded = false;
      if (!exercise.fitsGear(profile.gear)) {
        final fitting = _resolve(
          exercise,
          (item) => !item.fitsGear(profile.gear),
        );
        if (fitting != null && fitting.subPattern == exercise.subPattern) {
          exercise = fitting;
          reason = 'Matched to your equipment';
        } else {
          equipmentNeeded = true;
        }
      }
      if (exercise.id != original.id && reason != 'Skill slot') {
        reason ??= 'Adapted';
      }
      if (used.contains(exercise.id) && exercise.id != row.exerciseId) {
        continue;
      }
      used.add(exercise.id);
      if (exercise.id != row.exerciseId) {
        swaps.add(
          '${row.name} → ${exercise.name}${reason == null ? '' : ' ($reason)'}',
        );
      }
      final baseSets = ((choice?.sets ?? row.sets) * (choice?.volumeShare ?? 1))
          .round()
          .clamp(1, 99);
      final scaled = program.isTemplate
          ? scaledSets(
              baseSets,
              period.multiplier,
              isPrehab: row.block == CalBlock.prehab,
              isMainLift: mainLifts.contains(index),
            )
          : baseSets;
      final minValue = choice?.min ?? row.minValue;
      final hard =
          row.block == CalBlock.strength || row.block == CalBlock.power;
      items.add(
        _itemOfRow(
          row,
          program,
          day.index,
          week,
          index,
          period,
          sets: scaled,
          exercise: exercise,
          choice: exercise.id == (choice?.exerciseId ?? row.exerciseId)
              ? choice
              : null,
          swapReason: exercise.id == row.exerciseId ? null : reason,
          equipmentNeeded: equipmentNeeded,
          rest: restFor(
            row.rest,
            older: profile.isOlder && hard,
            heavyMainLift:
                mainLifts.contains(index) &&
                CalisthenicsPlanMapper.heavyPhases.any(
                  period.phase.toLowerCase().contains,
                ),
          ),
          max: hypermobile && row.block == CalBlock.skill && row.unit.isTimed
              ? minValue
              : null,
        ),
      );
    }
    final ordered = [...items]
      ..sort((a, b) {
        final rank = _rank(a.block).compareTo(_rank(b.block));
        return rank != 0 ? rank : a.seq.compareTo(b.seq);
      });
    return ordered;
  }

  static List<CalPlannedItem> _warmUp(
    CalProgram program,
    CalProgramDay day,
    int week,
    CalisthenicsProfile profile,
  ) => [
    if (profile.isOlder)
      CalPlannedItem(
        kind: CalItemKind.warmUp,
        programId: program.id,
        day: day.index,
        week: program.isTemplate ? 0 : week,
        seq: 0,
        exerciseId: olderRaise.id,
        name: olderRaise.name,
        sets: 1,
        min: olderRaiseMinutes * Duration.secondsPerMinute,
        max: olderRaiseMinutes * Duration.secondsPerMinute,
        unit: CalUnit.seconds,
        rest: 0,
        dose: '$olderRaiseMinutes min',
        purpose: olderRaise.purpose,
        minutes: olderRaiseMinutes.toDouble(),
      ),
    ..._routine(program, day, week, CalItemKind.warmUp),
  ];

  static List<CalPlannedItem> _routine(
    CalProgram program,
    CalProgramDay day,
    int week,
    CalItemKind kind,
  ) => [
    for (final step in CalisthenicsLibrary.routineOf(program.id, day.index))
      if (step.phase.isWarmUp == (kind == CalItemKind.warmUp))
        _itemOfStep(program, step, week, kind),
  ];

  static CalPlannedItem _itemOfStep(
    CalProgram program,
    CalRoutineStep step,
    int week,
    CalItemKind kind,
  ) {
    final dose = CalDose.parse(step.dose);
    return CalPlannedItem(
      kind: kind,
      programId: program.id,
      day: step.day,
      week: program.isTemplate ? 0 : week,
      seq: step.seq,
      exerciseId: step.drillId,
      name: step.name,
      sets: dose.sets,
      min: dose.value,
      max: dose.value,
      unit: dose.isTimed ? CalUnit.seconds : CalUnit.reps,
      rest: 0,
      effort: step.phase.label,
      dose: step.dose,
      purpose: step.purpose,
      minutes: step.minutes,
    );
  }

  static List<CalPlannedItem> _coolDown(
    CalProgram program,
    CalProgramDay day,
    int week, {
    CalProgram? addOn,
    CalProgramDay? addOnDay,
  }) {
    final main = _routine(program, day, week, CalItemKind.coolDown);
    if (addOn == null || addOnDay == null) return main;
    final extra = _routine(addOn, addOnDay, week, CalItemKind.coolDown);
    final seen = <String>{};
    final breath = <CalPlannedItem>[];
    final merged = <CalPlannedItem>[];
    for (final item in [...main, ...extra]) {
      if (!seen.add(item.exerciseId)) continue;
      if (CalisthenicsLibrary.routineOf(item.programId, item.day).any(
        (step) =>
            step.drillId == item.exerciseId && step.blockId == breathBlock,
      )) {
        breath.add(item);
      } else {
        merged.add(item);
      }
    }
    return [...merged, ...breath.take(1)];
  }

  static const int foundationBudget = 45;
  static const double raiseFloorMinutes = 2;
  static const double coolDownFloorMinutes = 1.5;

  static int? budgetFor(
    CalisthenicsProfile profile,
    int week, {
    int? calendarBudget,
  }) {
    final own = profile.sessionMinutes;
    final dose = profile.startDose;
    if (dose.foundationBlock && dose.appliesTo(week, _today())) {
      return own == null
          ? foundationBudget
          : (own < foundationBudget ? own : foundationBudget);
    }
    return own ?? calendarBudget;
  }

  static bool isRaise(CalPlannedItem item) =>
      item.kind == CalItemKind.warmUp &&
      item.effort == CalRoutinePhase.raise.label;

  static bool isJointPrep(CalPlannedItem item) =>
      item.kind == CalItemKind.warmUp &&
      item.effort == CalRoutinePhase.jointPrep.label;

  static List<CalPlannedItem> fitBudget(
    List<CalPlannedItem> items,
    int budget,
  ) {
    var fitted = [...items];
    var minutes = minutesOf(fitted);
    for (final block in const [CalBlock.accessory, CalBlock.core]) {
      while (minutes > budget) {
        final index = fitted.lastIndexWhere(
          (item) => item.isMain && item.block == block && item.sets > 0,
        );
        if (index < 0) break;
        final item = fitted[index];
        fitted = [...fitted];
        if (item.sets <= 1) {
          fitted.removeAt(index);
        } else {
          fitted[index] = item.copyWith(sets: item.sets - 1);
        }
        minutes = minutesOf(fitted);
      }
    }
    if (minutes > budget) {
      fitted = _shrink(fitted, isRaise, raiseFloorMinutes);
      minutes = minutesOf(fitted);
    }
    if (minutes > budget) {
      fitted = _shrink(
        fitted,
        (item) => item.kind == CalItemKind.coolDown,
        coolDownFloorMinutes,
      );
    }
    return fitted;
  }

  static List<CalPlannedItem> _shrink(
    List<CalPlannedItem> items,
    bool Function(CalPlannedItem item) matches,
    double floorMinutes,
  ) {
    final first = items.indexWhere(matches);
    if (first < 0) return items;
    return [
      for (var index = 0; index < items.length; index++)
        if (!matches(items[index]))
          items[index]
        else if (index == first)
          items[index].copyWith(minutes: floorMinutes),
    ];
  }

  static ({int push, int pull}) weeklyBalance(
    CalProgram program,
    int week,
    CalisthenicsProfile profile,
  ) {
    var push = 0;
    var pull = 0;
    for (final day in CalisthenicsLibrary.trainingDaysOf(program.id)) {
      final session = build(
        program: program,
        day: day,
        week: week,
        profile: profile,
      );
      push += session.setsOf(CalPattern.push);
      pull += session.setsOf(CalPattern.pull);
    }
    return (push: push, pull: pull);
  }
}
