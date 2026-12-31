typedef ContentJson = Map<String, dynamic>;

class ContentReader {
  const ContentReader(this.json, [this.base = const {}]);

  final Map<String, dynamic> json;
  final Map<String, dynamic> base;

  ContentJson get combined => {...base, ...json};

  T? _pick<T>(String key, T? Function(Object? value) parse) {
    if (json.containsKey(key)) {
      final value = parse(json[key]);
      if (value != null) return value;
    }
    return parse(base[key]);
  }

  bool _isCleared(String key) =>
      json.containsKey(key) && (json[key] == null || json[key] == '');

  String text(String key) =>
      _pick(key, (value) => value is String ? value : null) ?? '';

  String? textOrNull(String key) => _isCleared(key)
      ? null
      : _pick(
          key,
          (value) => value is String && value.isNotEmpty ? value : null,
        );

  int whole(String key) => wholeOrNull(key) ?? 0;

  int? wholeOrNull(String key) => _isCleared(key)
      ? null
      : _pick(
          key,
          (value) => value is num && value.isFinite ? value.round() : null,
        );

  double number(String key) => numberOrNull(key) ?? 0;

  double? numberOrNull(String key) => _isCleared(key)
      ? null
      : _pick(
          key,
          (value) => value is num && value.isFinite ? value.toDouble() : null,
        );

  bool flag(String key) =>
      _pick(key, (value) => value is bool ? value : null) ?? false;

  bool? flagOrNull(String key) => _isCleared(key)
      ? null
      : _pick(key, (value) => value is bool ? value : null);

  E choice<E extends Enum>(String key, List<E> values) =>
      _pick(key, (value) => _enumOf(value, values)) ?? values.first;

  E? choiceOrNull<E extends Enum>(String key, List<E> values) =>
      _isCleared(key) ? null : _pick(key, (value) => _enumOf(value, values));

  List<String> texts(String key) => _pick(key, _textsOf) ?? const [];

  List<E> choices<E extends Enum>(String key, List<E> values) =>
      _pick(key, (value) => _enumsOf(value, values)) ?? const [];

  List<Set<E>> choiceSets<E extends Enum>(String key, List<E> values) =>
      _pick(
        key,
        (value) => value is List
            ? [
                for (final item in value)
                  if (_enumsOf(item, values) case final any?
                      when any.isNotEmpty)
                    any.toSet(),
              ]
            : null,
      ) ??
      const [];

  Map<E, List<String>> textsByChoice<E extends Enum>(
    String key,
    List<E> values,
  ) =>
      _pick(
        key,
        (value) => value is Map
            ? {
                for (final choice in values)
                  if (_textsOf(value[choice.name]) case final texts?
                      when texts.isNotEmpty)
                    choice: texts,
              }
            : null,
      ) ??
      const {};

  Map<String, double> shares(String key) =>
      _pick(
        key,
        (value) => value is Map
            ? {
                for (final entry in value.entries)
                  if (entry.value case final num share)
                    '${entry.key}': share.toDouble(),
              }
            : null,
      ) ??
      const {};

  List<T> items<T>(String key, T Function(ContentReader reader) parse) =>
      _pick(
        key,
        (value) => value is List
            ? [
                for (final item in value)
                  if (item is Map)
                    parse(ContentReader(item.cast<String, dynamic>())),
              ]
            : null,
      ) ??
      const [];

  static List<String>? _textsOf(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is String && item.isNotEmpty) item,
        ]
      : null;

  static List<E>? _enumsOf<E extends Enum>(Object? value, List<E> values) =>
      value is List ? [for (final item in value) ?_enumOf(item, values)] : null;

  static E? _enumOf<E extends Enum>(Object? value, List<E> values) {
    for (final item in values) {
      if (item.name == value) return item;
    }
    return null;
  }
}
