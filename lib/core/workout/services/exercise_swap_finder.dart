import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/workout/models/exercise.dart' show Equipment;
import 'package:floww/core/workout/models/workout_discipline.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/joint_safety.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/services/yoga_class_builder.dart';

class ExerciseSwapFinder {
  const ExerciseSwapFinder({
    required this.planned,
    required this.catalog,
    this.joints = const {},
  });

  static const double _leastShare = 0.5;
  static const double _mainBonus = 2;
  static const Set<Equipment> _lowLoad = {
    Equipment.machine,
    Equipment.cable,
    Equipment.band,
  };

  final List<WorkoutEntryEntity> planned;
  final List<ExerciseCatalogEntry> catalog;
  final Set<GymJoint> joints;

  static Set<GymJoint> jointsOf(MuscleGroup area) => switch (area) {
    MuscleGroup.shoulders => const {GymJoint.shoulder},
    MuscleGroup.biceps || MuscleGroup.triceps => const {GymJoint.elbow},
    MuscleGroup.quadriceps => const {GymJoint.knee},
    MuscleGroup.back => const {GymJoint.lowerBack},
    _ => const {},
  };

  static double shareOf(WorkoutEntryEntity entry, MuscleGroup area) {
    var best = 0.0;
    for (final MapEntry(:key, :value) in entry.muscleShares.entries) {
      if (MuscleRecoveryService.groupOf(key) == area && value > best) {
        best = value;
      }
    }
    return best;
  }

  WorkoutEntryEntity? hardestOn(MuscleGroup area) {
    WorkoutEntryEntity? best;
    var bestScore = 0.0;
    for (final entry in planned) {
      final share = shareOf(entry, area);
      final isLoading = JointSafety.loadsNamed(
        entry.exerciseId,
        entry.name,
        joints,
      );
      if (!isLoading && share < _leastShare) continue;
      final isMain = entry.section == WorkoutSectionKind.main;
      final score = share + (isLoading ? 1 : 0) + (isMain ? _mainBonus : 0);
      if (score <= bestScore) continue;
      best = entry;
      bestScore = score;
    }
    return best;
  }

  List<ExerciseCatalogEntry> optionsFor(WorkoutEntryEntity entry) {
    final byId = {for (final item in catalog) item.id: item};
    final taken = {for (final item in planned) item.exerciseId};
    final discipline = WorkoutDiscipline.ofEntries(planned);
    bool isOpen(ExerciseCatalogEntry item) =>
        !taken.contains(item.id) &&
        !JointSafety.loads(item, joints) &&
        !_isPractice(item.id);
    final fitting = [
      for (final item in catalog)
        if (item.id == entry.exerciseId ||
            isOpen(item) && discipline.offers(item))
          item,
    ];
    final matches = WorkoutPlanService.alternativesOf(entry, fitting);
    final similar = {...matches.where(discipline.owns), ...matches};
    final pattern = _patternOf(entry.exerciseId);
    return {
      for (final id in _curatedFor(entry.exerciseId))
        if (byId[id] case final item? when isOpen(item)) item,
      for (final item in similar)
        if (pattern != null && _patternOf(item.id) == pattern) item,
      if (joints.isNotEmpty)
        for (final item in similar)
          if (_lowLoad.contains(item.equipment)) item,
      ...similar,
    }.toList();
  }

  List<String> _curatedFor(String id) {
    if (YogaPosturesData.byId(id) != null) {
      final posture = YogaClassBuilder.resolve(
        id,
        JointSafety.cautionsOf(joints),
      );
      return [?posture?.id];
    }
    if (joints.isEmpty) return const [];
    return [
      for (final joint in joints) ?GymScreening.jointSwaps[joint]?[id],
      ?GymScreening.lockMap[id]?.swapId,
      ..._easierThan(id),
    ];
  }

  static List<String> _easierThan(String id) {
    final easier = <String>[];
    String? next = _regressionOf(id);
    while (next != null && !easier.contains(next)) {
      easier.add(next);
      next = _regressionOf(next);
    }
    return easier;
  }

  static String? _regressionOf(String id) =>
      GymLibrary.exercise(id)?.regressionId ??
      CalisthenicsLibrary.exercise(id)?.regressionId;

  static String? _patternOf(String id) =>
      GymLibrary.exercise(id)?.subPattern ??
      CalisthenicsLibrary.exercise(id)?.subPattern;

  static bool _isPractice(String id) {
    final move = CalisthenicsLibrary.exercise(id);
    return move != null &&
        (move.skillId != null ||
            move.category == CalCategory.skill ||
            move.type == CalExerciseType.test);
  }
}
