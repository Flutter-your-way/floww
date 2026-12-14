import 'dart:math' as math;

import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';

enum SessionDoseMode { normal, restore, trainingDone }

class DoseRow {
  const DoseRow({
    this.isPrehab = false,
    this.isSkill = false,
    this.isMainLift = false,
    this.isTest = false,
    this.isMobility = false,
    this.areas = const {},
  });

  static const DoseRow plain = DoseRow();

  final bool isPrehab;
  final bool isSkill;
  final bool isMainLift;
  final bool isTest;
  final bool isMobility;
  final Set<ProtectedArea> areas;

  bool get isTagged => areas.isNotEmpty;
}

class SessionWeek {
  const SessionWeek({
    this.isDeload = false,
    this.isHeavy = false,
    this.isTest = false,
    this.blocksTopSets = false,
    this.isUltraBeginner = false,
    this.isKeySession = false,
  });

  static const SessionWeek standard = SessionWeek();

  final bool isKeySession;

  SessionWeek withKeySession(bool value) => SessionWeek(
    isDeload: isDeload,
    isHeavy: isHeavy,
    isTest: isTest,
    blocksTopSets: blocksTopSets,
    isUltraBeginner: isUltraBeginner,
    isKeySession: value,
  );

  final bool isDeload;
  final bool isHeavy;
  final bool isTest;
  final bool blocksTopSets;
  final bool isUltraBeginner;
}

class SessionDoseResult {
  const SessionDoseResult({
    required this.plan,
    required this.notes,
    required this.mode,
  });

  final WorkoutPlanEntity plan;
  final List<String> notes;
  final SessionDoseMode mode;
}

class SessionDose {
  const SessionDose._();

  static const String restorePrefix = 'restore-';
  static const String shortPrefix = 'short-';
  static const int zoneTwoMinutes = 12;
  static const double strainShare = 0.7;
  static const double lightSteadyShare = 0.7;
  static const int steadyReserve = 1;
  static const int minReserve = 2;
  static const int holdEarlierSeconds = 3;
  static const int minSets = 1;

  static bool isShortPlan(WorkoutPlanEntity plan) =>
      plan.exercises.isNotEmpty &&
      plan.exercises.every((entry) => entry.id.startsWith(shortPrefix));

  static bool isExcludedFromProgression(String entryId) =>
      entryId.startsWith(restorePrefix) || entryId.startsWith(shortPrefix);

  static int scaled(int sets, double share) =>
      math.max(minSets, (sets * share).round());

  static SessionDoseResult apply(
    WorkoutPlanEntity plan, {
    required WorkoutReadiness context,
    Map<String, DoseRow> rows = const {},
    SessionWeek week = SessionWeek.standard,
    ExerciseCatalogEntry? zoneTwo,
  }) {
    DoseRow rowOf(WorkoutEntryEntity entry) => rows[entry.id] ?? DoseRow.plain;

    final moveNote = week.isKeySession
        ? ' This is a key session, so it moves to your next FLOW or STEADY day.'
        : ' This session drops for the week.';
    if (context.trainingDone) {
      return _recovery(
        plan,
        rowOf,
        mode: SessionDoseMode.trainingDone,
        zoneTwo: null,
        note:
            "Today's training is done: your outside activity already did the "
            'work. 15 min of mobility and prehab instead.$moveNote',
      );
    }
    if (context.isRestore) {
      return _recovery(
        plan,
        rowOf,
        mode: SessionDoseMode.restore,
        zoneTwo: zoneTwo,
        note:
            'RESTORE day: an easy walk, your prehab and the cooldown. Nothing '
            'heavy, and no skill or tendon-loading work.$moveNote',
      );
    }

    final notes = <String>[];
    var entries = [...plan.exercises];

    if (context.protectedAreas.isNotEmpty) {
      final before = entries.length;
      entries = [
        for (final entry in entries)
          if (entry.section != WorkoutSectionKind.main ||
              rowOf(entry).areas.intersection(context.protectedAreas).isEmpty)
            entry,
      ];
      if (entries.length < before) {
        notes.add(
          '${context.sport ?? 'Your sport'} loaded those areas, so WAVE held '
          '${before - entries.length} '
          '${before - entries.length == 1 ? 'exercise' : 'exercises'} that '
          'work them for now.',
        );
      }
    }

    if (context.scalesForStrain) {
      entries = [
        for (final entry in entries)
          if (entry.section == WorkoutSectionKind.main && rowOf(entry).isTest)
            null
          else if (entry.section == WorkoutSectionKind.main &&
              !rowOf(entry).isPrehab)
            entry.copyWith(targetSets: scaled(entry.targetSets, strainShare))
          else
            entry,
      ].whereType<WorkoutEntryEntity>().toList();
      notes.add(
        'You already trained hard outside today: volume is down 30%, with no '
        'PRs, max attempts or tests.',
      );
    } else if (context.dropsTopSet) {
      final index = _firstMainLift(entries, rowOf);
      if (index != null && entries[index].targetSets > minSets) {
        entries[index] = entries[index].copyWith(
          targetSets: entries[index].targetSets - 1,
        );
        notes.add(
          'Some outside activity today, so the top set comes off '
          '${entries[index].name}. The plan stays.',
        );
      }
    }

    if (context.isSteady && !week.isDeload) {
      entries = [
        for (final entry in entries)
          entry.section == WorkoutSectionKind.main && !rowOf(entry).isPrehab
              ? _steady(entry, light: context.lightSteady)
              : entry,
      ];
      notes.add(
        context.lightSteady
            ? 'Light STEADY after two RESTORE days: every set stops one rep '
                  'earlier and volume is down 30%.'
            : 'STEADY day: every set stops one rep earlier, with no max '
                  'attempts or PRs.',
      );
    }

    if (week.isDeload &&
        (context.isSteady || context.isFlow) &&
        !context.scalesForStrain) {
      notes.add('Deload week wins: same stage, lighter dose.');
    }

    final canTopSet =
        context.isFlow &&
        context.pushPreference == PushPreference.pushMe &&
        week.isHeavy &&
        !week.isUltraBeginner &&
        !week.blocksTopSets &&
        !week.isDeload &&
        !week.isTest &&
        !context.holdsMaxEfforts &&
        !context.dropsTopSet;
    if (canTopSet) {
      final index = _firstMainLift(entries, rowOf);
      if (index != null) {
        entries[index] = entries[index].copyWith(
          targetSets: entries[index].targetSets + 1,
        );
        notes.add(
          'Push me + FLOW in a heavy week: one extra top set on '
          '${entries[index].name}.',
        );
      }
    }

    if (context.holdsMaxEfforts) {
      notes.add(
        'Max tests stay submaximal: stop at RPE 8 and breathe through '
        'every rep until your doctor clears you.',
      );
    }

    return SessionDoseResult(
      plan: plan.copyWith(exercises: entries),
      notes: notes,
      mode: SessionDoseMode.normal,
    );
  }

  static const int shortMinutes = 15;
  static const int shortSets = 2;
  static const int shortPrepSeconds = 180;
  static const int shortWalkSeconds = 60;
  static const int shortPrepItems = 2;

  static WorkoutPlanEntity shortSession(
    WorkoutPlanEntity plan, {
    Map<String, DoseRow> rows = const {},
  }) {
    DoseRow rowOf(WorkoutEntryEntity entry) => rows[entry.id] ?? DoseRow.plain;
    final mains = [
      for (final entry in plan.exercises)
        if (entry.section == WorkoutSectionKind.main && !rowOf(entry).isPrehab)
          entry,
    ];
    final skills = [
      for (final entry in mains)
        if (rowOf(entry).isSkill) entry,
    ];
    final lifts = [
      for (final entry in mains)
        if (rowOf(entry).isMainLift) entry,
    ];
    final strength = [
      for (final entry in mains)
        if (!rowOf(entry).isSkill) entry,
    ];
    final picked = <WorkoutEntryEntity>[
      if (skills.isNotEmpty) skills.first,
      if (skills.isNotEmpty && lifts.isNotEmpty) lifts.first,
      if (skills.isNotEmpty && lifts.isEmpty && strength.isNotEmpty)
        strength.first,
      if (skills.isEmpty) ...(lifts.isNotEmpty ? lifts : strength).take(2),
      if (skills.isNotEmpty && lifts.isEmpty && strength.isEmpty)
        ...skills.skip(1).take(1),
    ];
    final prep = [
      for (final entry in plan.exercises)
        if (entry.section == WorkoutSectionKind.warmUp) entry,
    ].reversed.take(shortPrepItems).toList().reversed;
    final walk = [
      for (final entry in plan.exercises)
        if (entry.section == WorkoutSectionKind.coolDown) entry,
    ].take(1);
    return plan.copyWith(
      name: '${plan.name} · 15 min',
      durationMinutes: shortMinutes,
      isAdapted: true,
      insight:
          'The 15-min version: joint prep, your first skill and main lift at '
          'a steady effort, then a 1-min breathing walk. It keeps your streak; '
          'the full session is still owed and this one does not count toward '
          'progression.',
      exercises: [
        for (final entry in prep)
          entry.copyWith(
            id: '$shortPrefix${entry.id}',
            targetReps: entry.isTimed
                ? math.min(entry.targetReps, shortPrepSeconds ~/ shortPrepItems)
                : entry.targetReps,
          ),
        for (final entry in picked)
          _steady(entry, light: false).copyWith(
            id: '$shortPrefix${entry.id}',
            targetSets: math.min(shortSets, entry.targetSets),
          ),
        for (final entry in walk)
          entry.copyWith(
            id: '$shortPrefix${entry.id}',
            targetSets: 1,
            targetReps: shortWalkSeconds,
            trackingMode: TrackingMode.duration,
          ),
      ],
    );
  }

  static int? _firstMainLift(
    List<WorkoutEntryEntity> entries,
    DoseRow Function(WorkoutEntryEntity) rowOf,
  ) {
    for (var index = 0; index < entries.length; index++) {
      if (rowOf(entries[index]).isMainLift) return index;
    }
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      if (entry.section == WorkoutSectionKind.main &&
          !rowOf(entry).isPrehab &&
          !rowOf(entry).isSkill) {
        return index;
      }
    }
    return null;
  }

  static WorkoutEntryEntity _steady(
    WorkoutEntryEntity entry, {
    required bool light,
  }) {
    final sets = light ? scaled(entry.targetSets, lightSteadyShare) : null;
    if (entry.isTimed) {
      return entry.copyWith(
        targetSets: sets,
        targetReps: math.max(1, entry.targetReps - holdEarlierSeconds),
      );
    }
    return entry.copyWith(
      targetSets: sets,
      repsInReserve: math.max(minReserve, entry.repsInReserve + steadyReserve),
    );
  }

  static SessionDoseResult _recovery(
    WorkoutPlanEntity plan,
    DoseRow Function(WorkoutEntryEntity) rowOf, {
    required SessionDoseMode mode,
    required ExerciseCatalogEntry? zoneTwo,
    required String note,
  }) {
    final kept = <WorkoutEntryEntity>[
      if (zoneTwo != null)
        WorkoutEntryEntity.fromCatalog(
          zoneTwo,
          id: '${restorePrefix}zone-2',
          section: WorkoutSectionKind.main,
          sets: 1,
          reps: zoneTwoMinutes * Duration.secondsPerMinute,
          restSeconds: 0,
        ).copyWith(trackingMode: TrackingMode.duration),
      for (final entry in plan.exercises)
        if (entry.section == WorkoutSectionKind.coolDown ||
            (entry.section == WorkoutSectionKind.main &&
                (rowOf(entry).isPrehab || rowOf(entry).isMobility) &&
                !rowOf(entry).isTagged))
          entry.copyWith(id: '$restorePrefix${entry.id}'),
    ];
    return SessionDoseResult(
      plan: plan.copyWith(
        exercises: kept,
        durationMinutes: math.min(
          plan.durationMinutes,
          mode == SessionDoseMode.restore ? 30 : 15,
        ),
      ),
      notes: [note],
      mode: mode,
    );
  }
}
