import 'package:floww/config/entities/workout_exercise_entity.dart';

class ExerciseNameMatcher {
  const ExerciseNameMatcher._();

  static final RegExp _separators = RegExp('[^a-z0-9]+');
  static final RegExp _detail = RegExp(r'\s*\(.*$');
  static const int _shortWord = 3;
  static const Set<String> _shortPlurals = {'ups', 'abs'};

  static Set<String> wordsOf(String value) => _wordsIn(value).toSet();

  static List<String> _wordsIn(String value) => [
    for (final word in value.toLowerCase().split(_separators))
      if (word.isNotEmpty)
        _isPlural(word) ? word.substring(0, word.length - 1) : word,
  ];

  static bool _isPlural(String word) =>
      _shortPlurals.contains(word) ||
      word.length > _shortWord && word.endsWith('s') && !word.endsWith('ss');

  static ExerciseCatalogEntry? exact(
    Iterable<ExerciseCatalogEntry> catalog,
    String name,
  ) {
    final wanted = wordsOf(name);
    if (wanted.isEmpty) return null;
    bool isSame(String other) {
      final words = wordsOf(other);
      return words.length == wanted.length && words.containsAll(wanted);
    }

    return catalog.where((exercise) => isSame(exercise.name)).firstOrNull ??
        catalog
            .where((exercise) => isSame(exercise.name.replaceAll(_detail, '')))
            .firstOrNull;
  }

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

  static bool mentions(String text, String name) {
    final wanted = wordsOf(name).join(' ');
    return wanted.isNotEmpty &&
        ' ${_wordsIn(text).join(' ')} '.contains(' $wanted ');
  }

  static bool finds(String name, String query) {
    final text = _plain(name);
    final wanted = _plain(query);
    return wanted.isEmpty ||
        text.contains(wanted) ||
        text.replaceAll(' ', '').contains(wanted.replaceAll(' ', '')) ||
        wanted.split(' ').every((word) => ' $text'.contains(' $word'));
  }

  static String _plain(String value) =>
      value.toLowerCase().replaceAll(_separators, ' ').trim();

  static bool sharesStem(String a, String b) =>
      a == b ||
      (a.length > _shortWord && b.startsWith(a)) ||
      (b.length > _shortWord && a.startsWith(b));
}
