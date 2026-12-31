import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/workout/models/custom_exercise.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/workout_exercise_request.dart';
import 'package:floww/core/workout/services/custom_exercise_pool.dart';
import 'package:floww/core/workout/services/exercise_name_matcher.dart';
import 'package:floww/core/workout/services/joint_safety.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';

class CustomExerciseFinder {
  CustomExerciseFinder({required this.pool, required this.catalog});

  static const String _idPrefix = 'wave-';
  static final RegExp _separators = RegExp('[^a-z0-9]+');
  static const Set<String> _fillers = {
    'exercise',
    'movement',
    'any',
    'no',
    'all',
    'the',
    'work',
    'day',
    'loading',
    'lift',
    'move',
  };
  static const Map<String, String> _common = {
    'squat': 'Barbell back squat',
    'back squat': 'Barbell back squat',
    'bench': 'Barbell bench press',
    'bench press': 'Barbell bench press',
    'incline bench press': 'Incline barbell bench press',
    'deadlift': 'Barbell deadlift (conventional)',
    'romanian deadlift': 'Barbell Romanian deadlift',
    'overhead press': 'Standing barbell overhead press',
    'shoulder press': 'Seated dumbbell shoulder press',
    'row': 'Barbell bent-over row',
    'barbell row': 'Barbell bent-over row',
    'dip': 'Parallel-bar dip',
    'lunge': 'Dumbbell walking lunge',
    'chin up': 'Pull-up',
    'cable crossover': 'Cable fly (high to low)',
    'running': 'Brisk walk or easy jog (outdoors)',
    'run': 'Brisk walk or easy jog (outdoors)',
    'cardio': 'Zone-2 cardio (bike, incline walk or rower)',
  };
  static const Map<String, List<String>> _muscleWords = {
    'bicep': ['Biceps'],
    'tricep': ['Triceps'],
    'forearm': ['Forearms'],
    'chest': ['Chest'],
    'pec': ['Chest'],
    'back': ['Back', 'Lower back'],
    'lat': ['Back'],
    'shoulder': ['Shoulders', 'Rear delts'],
    'delt': ['Shoulders', 'Rear delts'],
    'leg': ['Quads', 'Hamstrings & glutes', 'Calves'],
    'quad': ['Quads'],
    'hamstring': ['Hamstrings & glutes'],
    'glute': ['Hamstrings & glutes'],
    'calf': ['Calves'],
    'calves': ['Calves'],
    'calve': ['Calves'],
    'arm': ['Biceps', 'Triceps', 'Forearms'],
    'core': ['Core'],
    'ab': ['Core'],
    'cardio': ['Conditioning'],
  };
  static const String _overhead = 'overhead';
  static const String _press = 'press';
  static final RegExp _overheadPress = RegExp(
    r'overhead.*press|shoulder press|push press|military|arnold|'
    r'handstand push|pike (push|press|hspu)',
  );
  static final RegExp _impact = RegExp(
    r'jump|landing|\bhops?\b|burpee|explosive|plyo',
  );
  static const Set<String> _impactWords = {
    'jump',
    'jumping',
    'plyometric',
    'plyo',
    'impact',
    'high',
  };
  static const Map<String, MuscleGroup> _groups = {
    'Chest': MuscleGroup.chest,
    'Back': MuscleGroup.back,
    'Lower back': MuscleGroup.back,
    'Shoulders': MuscleGroup.shoulders,
    'Rear delts': MuscleGroup.shoulders,
    'Biceps': MuscleGroup.arms,
    'Triceps': MuscleGroup.arms,
    'Forearms': MuscleGroup.arms,
    'Quads': MuscleGroup.legs,
    'Hamstrings & glutes': MuscleGroup.legs,
    'Calves': MuscleGroup.legs,
    'Core': MuscleGroup.core,
    'Conditioning': MuscleGroup.cardio,
  };

  final List<CustomExercise> pool;
  final List<ExerciseCatalogEntry> catalog;
  final Map<String, ExerciseCatalogEntry> created = {};

  late final Map<String, CustomExercise> _byId = {
    for (final exercise in GymLibrary.exercises)
      exercise.id: CustomExercisePool.ofGym(exercise),
    for (final item in pool) item.id: item,
  };

  CustomExercise named(WorkoutExerciseRequest request, List<String> muscles) {
    final entry =
        _existing(request.name) ??
        created.putIfAbsent(
          _idOf(request.name),
          () => _newEntry(request, muscles),
        );
    return _byId[entry.id] ??
        CustomExercise(
          entry: entry,
          muscle: muscles.firstOrNull ?? '',
          variety: entry.id,
          isCompound: entry.muscleShares.length > 1,
        );
  }

  ExerciseCatalogEntry? _existing(String name) {
    final words = ExerciseNameMatcher.wordsOf(name);
    final usual = _common[words.join(' ')];
    final entries = [for (final item in pool) item.entry];
    final library = [for (final item in _byId.values) item.entry];
    final exact =
        ExerciseNameMatcher.exact(entries, usual ?? name) ??
        ExerciseNameMatcher.exact(library, name) ??
        ExerciseNameMatcher.exact([
          for (final item in CustomExercisePool.library) item.entry,
        ], name);
    if (exact != null) return exact;
    if (usual != null) {
      final match = ExerciseNameMatcher.match(entries, usual);
      if (match != null) return match;
    }
    final match =
        ExerciseNameMatcher.match(entries, name) ??
        ExerciseNameMatcher.match(library, name) ??
        ExerciseNameMatcher.match(catalog, name);
    if (match != null) return match;
    final muscles = {for (final word in words) ...?_muscleWords[word]};
    if (muscles.isEmpty) return null;
    final rest = words.difference(_muscleWords.keys.toSet());
    return ExerciseNameMatcher.matchWords([
      for (final item in [...pool, ..._byId.values])
        if (muscles.contains(item.muscle)) item.entry,
    ], rest);
  }

  static String _idOf(String name) =>
      '$_idPrefix${name.trim().toLowerCase().split(_separators).where((word) => word.isNotEmpty).join('-')}';

  static ExerciseCatalogEntry _newEntry(
    WorkoutExerciseRequest request,
    List<String> muscles,
  ) {
    final words = ExerciseNameMatcher.wordsOf(request.name);
    final equipment = Equipment.values
        .where((item) => words.contains(item.name))
        .firstOrNull;
    final name = request.name.trim();
    return WorkoutCatalogService.customEntry(
      id: _idOf(name),
      name: '${name[0].toUpperCase()}${name.substring(1)}',
      group: _groups[muscles.firstOrNull] ?? MuscleGroup.other,
      equipment:
          equipment ??
          (request.weightKg > 0 ? Equipment.dumbbell : Equipment.bodyweight),
      isTimed: request.seconds > 0,
    );
  }

  static bool isAvoided(CustomExercise exercise, String term) {
    if (JointSafety.isOnlyJoint(term)) return false;
    final words = ExerciseNameMatcher.wordsOf(term).difference(_fillers);
    if (words.isEmpty) return false;
    if (words.every(_muscleWords.containsKey)) {
      return words.any((word) => _muscleWords[word]!.contains(exercise.muscle));
    }
    final name = exercise.entry.name.toLowerCase();
    if (_isOverhead(words)) {
      return _overheadPress.hasMatch(name) ||
          (!words.any(_isPress) && name.contains(_overhead));
    }
    if (words.every(_impactWords.contains)) return _impact.hasMatch(name);
    final own = {
      ...ExerciseNameMatcher.wordsOf(exercise.entry.name),
      exercise.entry.equipment.name,
    };
    return words.every(
      (word) => own.any((item) => ExerciseNameMatcher.sharesStem(word, item)),
    );
  }

  static bool _isPress(String word) => word.startsWith(_press);

  static bool _isOverhead(Set<String> words) =>
      words.every((word) => word == _overhead || _isPress(word)) &&
          words.contains(_overhead) ||
      words.length == 2 && words.contains('shoulder') && words.any(_isPress);
}
