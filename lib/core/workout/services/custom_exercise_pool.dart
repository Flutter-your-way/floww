import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_gear.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_catalog.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/gym/models/gym_exercise.dart';
import 'package:floww/core/gym/models/gym_profile.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_catalog.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/gym/services/gym_screening.dart';
import 'package:floww/core/workout/models/custom_exercise.dart';
import 'package:floww/core/workout/services/joint_safety.dart';

class CustomExercisePool {
  const CustomExercisePool._();

  static const String mobility = 'Mobility';
  static const String conditioning = 'Conditioning';
  static const Set<CalGear> gymGear = {
    CalGear.pullUpBar,
    CalGear.dipBars,
    CalGear.lowBar,
    CalGear.bands,
  };
  static const Map<String, String> _muscles = {
    'Quadriceps': 'Quads',
    'Hamstrings': 'Hamstrings & glutes',
    'Glutes': 'Hamstrings & glutes',
  };
  static const Set<CalCategory> _strength = {
    CalCategory.push,
    CalCategory.pull,
    CalCategory.legs,
    CalCategory.core,
  };
  static const Set<CalCategory> _movement = {
    CalCategory.prehab,
    CalCategory.mobility,
  };
  static final RegExp _detail = RegExp(r'\s*(\(|,|→|\+).*$');
  static final RegExp _courseOnly = RegExp(r'day \d|singles');
  static final Map<RegExp, Set<CalGear>> _kit = {
    RegExp('inverted row'): {CalGear.lowBar, CalGear.rings},
    RegExp('pull-up|chin-up|hang|toes-to-bar'): {
      CalGear.pullUpBar,
      CalGear.rings,
    },
    RegExp(r'\bdips?\b'): {CalGear.dipBars, CalGear.rings},
    RegExp('band|pallof'): {CalGear.bands},
    RegExp('ab.wheel|nordic'): {...CalGear.values},
  };

  static List<CustomExercise> get library => [
    for (final exercise in GymLibrary.exercises) ofGym(exercise),
    for (final exercise in CalisthenicsLibrary.exercisesAll) _ofCal(exercise),
  ];

  static List<CustomExercise> gym(GymProfile profile) {
    final held = GymScreening.heldTagsOf(profile);
    final curated = {
      for (final program in GymLibrary.programs)
        if (program.level == profile.level)
          for (final day in program.trainingDays)
            for (final row in GymLibrary.rowsOf(program.id, day.index))
              row.exerciseId,
    };
    final fitting = [
      for (final exercise in GymLibrary.exercises)
        if (profile.level.isAtLeast(exercise.minLevel) &&
            exercise.fits(profile.gymType) &&
            !exercise.tags.any(held.contains) &&
            GymScreening.swapOf(exercise.id, profile) == null &&
            !JointSafety.loadsNamed(
              exercise.id,
              exercise.name,
              profile.painJoints,
            ))
          exercise,
    ];
    int rankOf(GymExercise exercise) =>
        (exercise.isCompound ? 0 : 2) + (curated.contains(exercise.id) ? 0 : 1);
    return [
      for (var rank = 0; rank <= 3; rank++)
        for (final exercise in fitting)
          if (rankOf(exercise) == rank) ofGym(exercise),
    ];
  }

  static CustomExercise ofGym(GymExercise exercise) => CustomExercise(
    entry: GymCatalog.entryOf(exercise.id)!,
    muscle: exercise.muscle,
    variety: exercise.subPattern,
    isCompound: exercise.isCompound,
  );

  static List<CustomExercise> bodyweight(
    GymProfile profile,
    Set<CalGear> gear,
  ) {
    final fitting = [
      for (final exercise in CalisthenicsLibrary.exercisesAll)
        if (_fits(exercise, profile, gear)) exercise,
    ]..sort((a, b) => _levelOf(b).order.compareTo(_levelOf(a).order));
    return [
      for (final exercise in fitting) _ofCal(exercise),
      for (final item in gym(profile.copyWith(gymType: GymType.home)))
        if (item.entry.isBodyweight && _hasKit(item.entry.name, gear)) item,
    ];
  }

  static CustomExercise _ofCal(CalExercise exercise) => CustomExercise(
    entry: CalisthenicsCatalog.entryOf(exercise.id)!,
    muscle: _muscleOf(exercise),
    variety: exercise.name.toLowerCase().replaceFirst(_detail, ''),
    isCompound: exercise.shares.length > 1,
  );

  static bool _hasKit(String name, Set<CalGear> gear) {
    final text = name.toLowerCase();
    return _kit.entries.every(
      (need) => !need.key.hasMatch(text) || need.value.any(gear.contains),
    );
  }

  static bool _fits(
    CalExercise exercise,
    GymProfile profile,
    Set<CalGear> gear,
  ) {
    final name = exercise.name.toLowerCase();
    return (_strength.contains(exercise.category) ||
            _movement.contains(exercise.category) ||
            exercise.category == CalCategory.conditioning) &&
        exercise.skillId == null &&
        exercise.type != CalExerciseType.test &&
        profile.level.isAtLeast(_levelOf(exercise)) &&
        exercise.fitsGear(gear) &&
        _hasKit(name, gear) &&
        !_courseOnly.hasMatch(name) &&
        !JointSafety.loadsNamed(exercise.id, name, profile.painJoints);
  }

  static CalLevel _levelOf(CalExercise exercise) =>
      exercise.minLevel ?? exercise.levels.firstOrNull ?? CalLevel.ub;

  static String _muscleOf(CalExercise exercise) {
    if (exercise.category == CalCategory.conditioning) return conditioning;
    if (_movement.contains(exercise.category)) return mobility;
    final first = exercise.shares.keys.firstOrNull ?? 'Core';
    return _muscles[first] ?? first;
  }
}
