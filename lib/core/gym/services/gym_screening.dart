import 'package:floww/core/workout/services/training_rules.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';
import 'package:floww/core/gym/models/gym_entry_key.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';

class GymLock {
  const GymLock({required this.screens, required this.swapId});

  final Set<GymScreen> screens;
  final String swapId;
}

class GymSwap {
  const GymSwap({required this.exerciseId, required this.reason});

  final String exerciseId;
  final String reason;
}

class GymScreening {
  GymScreening._();

  static const String landmine = 'GX-0023';
  static const String closeGripPushUp = 'GX-0017';
  static const String pushdown = 'GX-0054';
  static const String gobletSquat = 'GX-0062';
  static const String hipThrust = 'GX-0083';
  static const String legCurl = 'GX-0086';
  static const String gluteBridge = 'GX-0082';
  static const String slidingCurl = 'GX-0088';
  static const String stepUp = 'GX-0073';
  static const String reverseLunge = 'GX-0074';
  static const String trapBar = 'GX-0078';
  static const String conventionalDeadlift = 'GX-0079';
  static const String boxJump = 'GX-0114';
  static const String deadBug = 'GX-0101';
  static const Set<String> spinalFlexion = {
    'GX-0105',
    'GX-0106',
    'GX-0107',
    'GX-0108',
  };

  static const Map<String, GymLock> lockMap = {
    'GX-0021': GymLock(screens: {GymScreen.s2}, swapId: landmine),
    'GX-0020': GymLock(screens: {GymScreen.s2}, swapId: landmine),
    'GX-0022': GymLock(
      screens: {GymScreen.s2, GymScreen.s11},
      swapId: landmine,
    ),
    'GX-0012': GymLock(screens: {GymScreen.s3}, swapId: closeGripPushUp),
    'GX-0013': GymLock(screens: {GymScreen.s3}, swapId: closeGripPushUp),
    'GX-0011': GymLock(screens: {GymScreen.s3}, swapId: pushdown),
    'GX-0064': GymLock(screens: {GymScreen.s4}, swapId: gobletSquat),
    'GX-0065': GymLock(screens: {GymScreen.s4}, swapId: gobletSquat),
    'GX-0066': GymLock(screens: {GymScreen.s4}, swapId: gobletSquat),
    'GX-0078': GymLock(screens: {GymScreen.s5}, swapId: hipThrust),
    'GX-0079': GymLock(screens: {GymScreen.s5}, swapId: hipThrust),
    'GX-0081': GymLock(screens: {GymScreen.s5}, swapId: legCurl),
    'GX-0080': GymLock(screens: {GymScreen.s5}, swapId: legCurl),
    'GX-0077': GymLock(screens: {GymScreen.s5}, swapId: gluteBridge),
    'GX-0093': GymLock(screens: {GymScreen.s5}, swapId: gluteBridge),
    'GX-0089': GymLock(screens: {GymScreen.s5}, swapId: slidingCurl),
    'GX-0090': GymLock(screens: {GymScreen.s5}, swapId: slidingCurl),
    boxJump: GymLock(screens: {GymScreen.s12}, swapId: stepUp),
  };

  static const Map<GymJoint, Set<GymScreen>> jointScreens = {
    GymJoint.shoulder: {GymScreen.s2, GymScreen.s3},
    GymJoint.knee: {GymScreen.s4, GymScreen.s12},
    GymJoint.lowerBack: {GymScreen.s5},
  };

  static const Map<GymJoint, Set<GymLoadTag>> jointTags = {
    GymJoint.shoulder: {GymLoadTag.oh},
    GymJoint.elbow: {GymLoadTag.ef},
    GymJoint.knee: {GymLoadTag.kn},
    GymJoint.lowerBack: {GymLoadTag.sp},
  };

  static const Map<GymJoint, Map<String, String>> jointSwaps = {
    GymJoint.elbow: {'GX-0037': 'GX-0038', 'GX-0056': pushdown},
    GymJoint.wrist: {
      'GX-0066': gobletSquat,
      'GX-0050': 'GX-0051',
      'GX-0006': 'GX-0005',
      'GX-0007': 'GX-0005',
      'GX-0010': 'GX-0009',
      'GX-0021': 'GX-0020',
    },
    GymJoint.knee: {'GX-0068': reverseLunge},
    GymJoint.lowerBack: {
      'GX-0064': 'GX-0067',
      'GX-0065': 'GX-0067',
      'GX-0066': 'GX-0067',
      'GX-0047': 'GX-0045',
      'GX-0048': 'GX-0045',
    },
  };

  static const Set<GymScreen> askedScreens = {GymScreen.s11};

  static Set<GymJoint> jointsOf(GymSessionRow row, String exerciseId) => {
    for (final entry in jointTags.entries)
      if (row.tags.any(entry.value.contains)) entry.key,
    for (final entry in jointSwaps.entries)
      if (entry.value.containsKey(exerciseId)) entry.key,
  };

  static List<PainFlag> painFlagsOf(List<WorkoutSessionEntity> history) => [
    for (final session in history)
      if (session.isCompleted)
        for (final entry in session.exercises)
          if (GymEntryKey.parse(entry.id) case final key?)
            if (GymPlanMapper.rowOf(key) case final row?)
              if (entry.sets.any(
                (set) => (set.painScore ?? 0) >= TrainingRules.painFlagScore,
              ))
                for (final joint in jointsOf(row, entry.exerciseId))
                  PainFlag(joint: joint.answer, date: session.date),
  ];

  static Set<GymJoint> repeatPainOf(
    List<WorkoutSessionEntity> history,
    DateTime now,
  ) => {
    for (final joint in TrainingRules.repeatPainJoints(
      painFlagsOf(history),
      now,
    ))
      ?GymJoint.of(joint),
  };

  static List<GymScreen> placementScreensOf(
    GymProgram program,
    GymProfile profile,
  ) {
    final needed = <GymScreen>{
      for (final day in program.days)
        for (final row in GymLibrary.rowsOf(program.id, day.index))
          if (!dropsRow(row, profile)) ...?lockMap[row.exerciseId]?.screens,
      for (final joint in {...profile.painJoints, ...profile.screenedJoints})
        ...?jointScreens[joint],
    }..removeAll(askedScreens);
    return [
      for (final screen in GymScreen.values)
        if (needed.contains(screen)) screen,
    ];
  }

  static Set<GymScreen> lockedOf(GymProfile profile) => {
    ...profile.lockedScreens,
    for (final joint in profile.painJoints) ...?jointScreens[joint],
  };

  static Set<GymLoadTag> heldTagsOf(GymProfile profile) => {
    for (final joint in profile.painJoints) ...?jointTags[joint],
  };

  static bool dropsRow(GymSessionRow row, GymProfile profile) =>
      row.block == GymBlock.power &&
      (profile.painJoints.contains(GymJoint.knee) ||
          profile.isHighBmi ||
          profile.isOlder);

  static GymSwap? swapOf(String exerciseId, GymProfile profile) {
    for (final joint in profile.painJoints) {
      final swap = jointSwaps[joint]?[exerciseId];
      if (swap != null) {
        return GymSwap(
          exerciseId: swap,
          reason: '${joint.answer.toLowerCase()} pain',
        );
      }
    }
    final lock = lockMap[exerciseId];
    final locked = lockedOf(profile);
    if (lock != null && lock.screens.any(locked.contains)) {
      return GymSwap(
        exerciseId: lock.swapId,
        reason:
            lock.screens.contains(GymScreen.s11) &&
                locked.contains(GymScreen.s11)
            ? 'no breath-holding lifts'
            : 'screen not passed yet',
      );
    }
    if (exerciseId == conventionalDeadlift &&
        (profile.isOlder || profile.hasOsteoporosis)) {
      return const GymSwap(exerciseId: trapBar, reason: 'trap bar is kinder');
    }
    if (profile.hasOsteoporosis && spinalFlexion.contains(exerciseId)) {
      return const GymSwap(exerciseId: deadBug, reason: 'bone density');
    }
    if (exerciseId == boxJump &&
        (profile.isOlder || profile.isHighBmi || profile.hasOsteoporosis)) {
      return const GymSwap(exerciseId: stepUp, reason: 'step-ups over jumps');
    }
    return null;
  }

  static GymSwap? equipmentSwapOf(String exerciseId, GymType type) {
    var current = exerciseId;
    String? swapped;
    for (var hop = 0; hop < 3; hop++) {
      final exercise = GymLibrary.exercise(current);
      final next = exercise?.swapFor(type);
      if (next == null) break;
      swapped = next;
      current = next;
    }
    return swapped == null
        ? null
        : GymSwap(exerciseId: swapped, reason: type.label);
  }

  static String? gentlerOf(String exerciseId, Set<GymLoadTag> held) {
    var current = GymLibrary.exercise(exerciseId)?.regressionId;
    for (var hop = 0; hop < 4 && current != null; hop++) {
      final exercise = GymLibrary.exercise(current);
      if (exercise == null) return null;
      if (!exercise.tags.any(held.contains)) return exercise.id;
      current = exercise.regressionId;
    }
    return null;
  }
}
