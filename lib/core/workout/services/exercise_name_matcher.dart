import 'package:floww/config/entities/workout_exercise_entity.dart';

class ExerciseNameMatcher {
  const ExerciseNameMatcher._();

  static final RegExp _separators = RegExp('[^a-z0-9]+');
  static const int _shortWord = 3;

  static Set<String> wordsOf(String value) => {
    for (final word in value.toLowerCase().split(_separators))
      if (word.isNotEmpty)
        word.length > _shortWord && word.endsWith('s') && !word.endsWith('ss')
            ? word.substring(0, word.length - 1)
            : word,
  };

  static ExerciseCatalogEntry? match(
    Iterable<ExerciseCatalogEntry> catalog,
    String name,
  ) => matchWords(catalog, wordsOf(name));

  static ExerciseCatalogEntry? matchWords(
    Iterable<ExerciseCatalogEntry> catalog,
    Set<String> wanted,
  ) {
    if (wanted.isEmpty) return null;
    ExerciseCatalogEntry? best;
    var bestCount = 0;
    for (final exercise in catalog) {
      final words = wordsOf(exercise.name);
      if (!words.containsAll(wanted)) continue;
      if (words.length == wanted.length) return exercise;
      if (best == null || words.length < bestCount) {
        best = exercise;
        bestCount = words.length;
      }
    }
    return best;
  }

  static bool sharesStem(String a, String b) =>
      a == b ||
      (a.length > _shortWord && b.startsWith(a)) ||
      (b.length > _shortWord && a.startsWith(b));
}
