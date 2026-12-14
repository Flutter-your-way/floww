import 'dart:math' as math;

import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/config/theme/app_mode.dart';

class ReturnDose {
  const ReturnDose({
    required this.daysOff,
    required this.loadShare,
    required this.volumeShare,
    required this.firstSessionSteady,
    required this.reestimate,
  });

  static const ReturnDose none = ReturnDose(
    daysOff: 0,
    loadShare: 1,
    volumeShare: 1,
    firstSessionSteady: false,
    reestimate: false,
  );

  final int daysOff;
  final double loadShare;
  final double volumeShare;
  final bool firstSessionSteady;
  final bool reestimate;

  bool get changesDose => loadShare < 1 || volumeShare < 1;

  bool get isBreak => firstSessionSteady || changesDose;
}

class LoadStep {
  const LoadStep({required this.kg, this.addRep = false});

  final double kg;
  final bool addRep;
}

class PainFlag {
  const PainFlag({required this.joint, required this.date});

  final String joint;
  final DateTime date;
}

class TrainingRules {
  const TrainingRules._();

  static const int epleyReps = 30;
  static const int e1rmMinReps = 3;
  static const int e1rmMaxReps = 8;
  static const double e1rmMinRpe = 8;
  static const double gatePassShare = 0.8;
  static const int shortBreakDays = 5;
  static const int midBreakDays = 10;
  static const int longBreakDays = 28;
  static const double midBreakLoad = 0.9;
  static const double midBreakVolume = 0.7;
  static const double longBreakLoad = 0.8;
  static const double longBreakVolume = 0.6;
  static const double loadStepShare = 0.05;
  static const double smallestPlate = 0.5;
  static const double loadRounding = 0.5;
  static const int minSets = 1;
  static const double extraSetMultiplier = 1.1;
  static const int recentLiftDays = 28;
  static const int calibrationSessions = 2;
  static const int calibrationOverTarget = 2;
  static const double calibrationLoadShare = 0.9;

  static int targetEffortOf(AppThemeMode? state) => switch (state) {
    AppThemeMode.flow => 8,
    AppThemeMode.restore => 4,
    _ => 7,
  };

  static bool overTarget(WorkoutSessionEntity session) {
    final rpe = session.rpe;
    if (rpe == null) return false;
    final state = AppThemeMode.values.asNameMap()[session.state];
    return rpe - targetEffortOf(state) >= calibrationOverTarget;
  }

  static bool missedCalibration(List<WorkoutSessionEntity> programSessions) {
    final done = [
      for (final session in programSessions)
        if (session.isCompleted) session,
    ];
    return done.length == calibrationSessions && done.every(overTarget);
  }

  static const int painFlagScore = 3;
  static const int repeatPainCount = 3;
  static const int repeatPainWindowDays = 42;
  static const int persistentPainWeekDays = 7;
  static const int friendlyOptionDays = 28;

  static Set<String> repeatPainJoints(List<PainFlag> flags, DateTime now) {
    final byJoint = <String, List<DateTime>>{};
    for (final flag in flags) {
      final day = DateTime(flag.date.year, flag.date.month, flag.date.day);
      final days = byJoint.putIfAbsent(flag.joint, () => []);
      if (!days.contains(day)) days.add(day);
    }
    final today = DateTime(now.year, now.month, now.day);
    final joints = <String>{};
    for (final entry in byJoint.entries) {
      final days = entry.value..sort();
      for (final trigger in days) {
        if (today.difference(trigger).inDays > friendlyOptionDays) continue;
        bool within(DateTime day, int from, int to) {
          final gap = trigger.difference(day).inDays;
          return gap >= from && gap < to;
        }

        final inWindow = days
            .where((day) => within(day, 0, repeatPainWindowDays))
            .length;
        final thisWeek = days.any(
          (day) => within(day, 0, persistentPainWeekDays),
        );
        final lastWeek = days.any(
          (day) =>
              within(day, persistentPainWeekDays, persistentPainWeekDays * 2),
        );
        if (inWindow >= repeatPainCount || (thisWeek && lastWeek)) {
          joints.add(entry.key);
          break;
        }
      }
    }
    return joints;
  }

  static String repeatPainNoteOf(String joint) =>
      'Your ${joint.toLowerCase()} keeps flagging pain: please see a physio '
      'or doctor. For the next 4 weeks WAVE uses joint-friendly options, '
      'keeps your prehab in, and re-checks that joint (S7) before loading it '
      'again.';

  static const String calibrationNote =
      'Your first two sessions ran 2+ effort points over target, so WAVE '
      'dropped you one level. It climbs back as soon as the work feels right.';

  static double epley(double load, int reps) => load * (1 + reps / epleyReps);

  static double? e1rmOf(double load, int reps, {double? rpe}) {
    if (load <= 0 || reps < e1rmMinReps || reps > e1rmMaxReps) return null;
    if (rpe != null && rpe < e1rmMinRpe) return null;
    return epley(load, reps);
  }

  static bool passesGates(int cleared, int total) =>
      total > 0 && cleared / total >= gatePassShare - 1e-9;

  static ReturnDose returnDoseOf(int daysOff) {
    if (daysOff >= longBreakDays) {
      return ReturnDose(
        daysOff: daysOff,
        loadShare: longBreakLoad,
        volumeShare: longBreakVolume,
        firstSessionSteady: true,
        reestimate: true,
      );
    }
    if (daysOff >= midBreakDays) {
      return ReturnDose(
        daysOff: daysOff,
        loadShare: midBreakLoad,
        volumeShare: midBreakVolume,
        firstSessionSteady: true,
        reestimate: false,
      );
    }
    if (daysOff >= shortBreakDays) {
      return ReturnDose(
        daysOff: daysOff,
        loadShare: 1,
        volumeShare: 1,
        firstSessionSteady: true,
        reestimate: false,
      );
    }
    return ReturnDose.none;
  }

  static double roundLoad(double kg) =>
      (kg / loadRounding).round() * loadRounding;

  static LoadStep loadStepOf(
    double current,
    double increment, {
    bool microPlates = false,
  }) {
    final cap = current * loadStepShare;
    if (current <= 0 || increment <= cap + 1e-9) return LoadStep(kg: increment);
    if (microPlates) {
      final micro = (cap / smallestPlate).floor() * smallestPlate;
      return LoadStep(kg: math.max(smallestPlate, micro));
    }
    return const LoadStep(kg: 0, addRep: true);
  }

  static int setsFor(
    int sets,
    double multiplier, {
    required bool isMainLift,
    required bool isPrehab,
  }) {
    if (isPrehab) return sets;
    if (multiplier < 1) {
      return math.max(minSets, (sets * multiplier).round());
    }
    if (multiplier >= extraSetMultiplier - 1e-9 && isMainLift) return sets + 1;
    return sets;
  }
}
