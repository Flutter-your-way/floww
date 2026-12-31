import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:floww/core/training_content/models/content_reader.dart';

class ContentOverrides {
  ContentOverrides(this._byDomain, [this._revisions = const {}]);

  factory ContentOverrides.parse(
    Map<String, String> payloads, {
    Map<String, int> revisions = const {},
  }) {
    final domains = <String, Map<String, Map<String, ContentJson>>>{};
    for (final payload in payloads.entries) {
      try {
        domains[payload.key] = _domainOf(jsonDecode(payload.value));
      } on FormatException catch (error) {
        debugPrint('Skipped training content ${payload.key}: $error');
      }
    }
    return ContentOverrides(domains, revisions);
  }

  static final ContentOverrides none = ContentOverrides(const {});

  static const String _patchField = 'patch';

  final Map<String, Map<String, Map<String, ContentJson>>> _byDomain;
  final Map<String, int> _revisions;

  bool get isEmpty => _byDomain.values.every((domain) => domain.isEmpty);

  int revisionOf(String domain) => _revisions[domain] ?? 0;

  Map<String, ContentJson> of(String domain, String collection) =>
      _byDomain[domain]?[collection] ?? const {};

  static Map<String, Map<String, ContentJson>> _domainOf(Object? json) => {
    if (json is Map)
      for (final collection in json.entries)
        if (collection.value case final Map items)
          '${collection.key}': {
            for (final item in items.entries)
              if (item.value case {_patchField: final Map patch})
                '${item.key}': patch.cast<String, dynamic>(),
          },
  };
}

class TrainingContent {
  TrainingContent._();

  static const String gym = 'gym';
  static const String calisthenics = 'calisthenics';
  static const String yoga = 'yoga';
  static const String shared = 'shared';

  static const String programs = 'programs';
  static const String days = 'days';
  static const String exercises = 'exercises';
  static const String drills = 'drills';
  static const String sessions = 'sessions';
  static const String routines = 'routines';
  static const String weeks = 'weeks';
  static const String postures = 'postures';
  static const String module = 'module';

  static const String rowsField = 'rows';
  static const String hiddenField = 'hidden';
  static const String newField = 'isNew';
  static const String imageField = 'imageUrl';
  static const String nameField = 'name';

  static ContentOverrides _current = ContentOverrides.none;
  static int _revision = 0;
  static int _sequence = 0;

  static final StreamController<void> _changes = StreamController.broadcast();

  static final StreamController<void> _planChanges =
      StreamController.broadcast();

  static Stream<void> get changes => _changes.stream;

  static Stream<void> get planChanges => _planChanges.stream;

  static void announcePlans() => _planChanges.add(null);

  static int get revision => _revision;

  static ContentOverrides get current => _current;

  static void apply(ContentOverrides overrides) {
    _current = overrides;
    _revision = ++_sequence;
  }

  static void publish(ContentOverrides overrides) {
    apply(overrides);
    _changes.add(null);
  }

  static String stampOf(String domain) =>
      '$domain:${_current.revisionOf(domain)}|'
      '$shared:${_current.revisionOf(shared)}';

  static T using<T>(ContentOverrides overrides, T Function() read) {
    final previous = _current;
    final revision = _revision;
    apply(overrides);
    try {
      return read();
    } finally {
      _current = previous;
      _revision = revision;
    }
  }

  static T asBundled<T>(T Function() read) =>
      using(ContentOverrides.none, read);

  static Map<String, ContentJson> patchesOf(String domain, String collection) =>
      _current.of(domain, collection);

  static ContentJson? patchOf(String domain, String collection, String key) =>
      patchesOf(domain, collection)[key];

  static bool isHidden(String domain, String collection, String key) =>
      patchOf(domain, collection, key)?[hiddenField] == true;

  static const List<(String, String)> _exerciseSources = [
    (gym, exercises),
    (gym, drills),
    (calisthenics, exercises),
    (calisthenics, drills),
    (yoga, postures),
    (shared, exercises),
  ];

  static bool touchesExercise(String id) => _exerciseSources.any(
    (source) => patchOf(source.$1, source.$2, id) != null,
  );

  static bool hidesExercise(String id) =>
      _exerciseSources.any((source) => isHidden(source.$1, source.$2, id));

  static ContentJson? _programPatchOf(String programId) {
    for (final domain in const [gym, calisthenics]) {
      if (!programId.startsWith('$domain-')) continue;
      final id = programId.substring(domain.length + 1).toUpperCase();
      final patch = patchOf(domain, programs, id);
      if (patch != null) return patch;
    }
    return patchOf(shared, programs, programId);
  }

  static bool hidesProgram(String programId) =>
      _programPatchOf(programId)?[hiddenField] == true;

  static String? programImageOf(String programId) {
    final url = _programPatchOf(programId)?[imageField];
    return url is String && url.isNotEmpty ? url : null;
  }

  static String? imageOf(String exerciseId) {
    for (final (domain, collection) in _exerciseSources) {
      final url = patchOf(domain, collection, exerciseId)?[imageField];
      if (url is String && url.isNotEmpty) return url;
    }
    return null;
  }

  static List<T> merged<T>({
    required String domain,
    required String collection,
    required List<T> base,
    required String Function(T item) keyOf,
    required ContentJson Function(T item) toJson,
    required T Function(ContentReader reader) fromJson,
    String keyField = 'id',
  }) {
    final patches = patchesOf(domain, collection);
    if (patches.isEmpty) return base;
    final known = <String>{};
    final items = <T>[];
    for (final item in base) {
      final key = keyOf(item);
      known.add(key);
      final patch = patches[key];
      items.add(
        patch == null
            ? item
            : _safely(
                    '$domain/$collection/$key',
                    () => fromJson(ContentReader(patch, toJson(item))),
                  ) ??
                  item,
      );
    }
    for (final entry in patches.entries) {
      if (known.contains(entry.key) || entry.value[newField] != true) continue;
      final item = _safely(
        '$domain/$collection/${entry.key}',
        () => fromJson(ContentReader({...entry.value, keyField: entry.key})),
      );
      if (item != null) items.add(item);
    }
    return items;
  }

  static List<T> replacedRows<T>({
    required String domain,
    required String collection,
    required List<T> base,
    required String Function(T row) groupOf,
    required ContentJson Function(String group) identityOf,
    required T Function(ContentReader reader) fromJson,
    String? only,
  }) {
    final groups = <String, List<T>>{};
    for (final entry in patchesOf(domain, collection).entries) {
      if (only != null && entry.key != only) continue;
      final rows = entry.value[rowsField];
      if (rows is! List) continue;
      final parsed = _safely('$domain/$collection/${entry.key}', () {
        final identity = identityOf(entry.key);
        return [
          for (final row in rows)
            if (row is Map)
              fromJson(
                ContentReader({...row.cast<String, dynamic>(), ...identity}),
              ),
        ];
      });
      if (parsed != null) groups[entry.key] = parsed;
    }
    if (groups.isEmpty) return base;
    final result = <T>[];
    final placed = <String>{};
    for (final row in base) {
      final group = groupOf(row);
      final replacement = groups[group];
      if (replacement == null) {
        result.add(row);
      } else if (placed.add(group)) {
        result.addAll(replacement);
      }
    }
    for (final entry in groups.entries) {
      if (placed.add(entry.key)) result.addAll(entry.value);
    }
    return result;
  }

  static Map<String, String> renamed<T>({
    required String domain,
    required String collection,
    required List<T> base,
    required String Function(T item) keyOf,
    required String Function(T item) nameOf,
  }) {
    final patches = patchesOf(domain, collection);
    if (patches.isEmpty) return const {};
    return {
      for (final item in base)
        if (patches[keyOf(item)]?[nameField] case final String name
            when name.isNotEmpty && name != nameOf(item))
          keyOf(item): name,
    };
  }

  static T? _safely<T>(String label, T Function() build) {
    try {
      return build();
    } catch (error) {
      debugPrint('Skipped training content $label: $error');
      return null;
    }
  }
}

class ContentCache<T> {
  ContentCache(this._build);

  final T Function() _build;
  int _revision = -1;
  late T _value;

  T get value {
    if (_revision != TrainingContent.revision) {
      _value = _build();
      _revision = TrainingContent.revision;
    }
    return _value;
  }
}
