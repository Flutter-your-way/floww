import 'package:floww/core/workout/services/exercise_name_matcher.dart';
import 'package:flutter/material.dart';

import 'package:floww/core/training_content/providers/live_content_mixin.dart';
import 'package:floww/core/workout/models/exercise_view_data.dart';
import 'package:floww/core/workout/models/move_library_view_data.dart';

abstract class MoveLibraryViewModel extends ChangeNotifier
    with LiveContentMixin {
  MoveLibraryViewModel({String initialFocus = allKey})
    : _focusKey = initialFocus {
    watchContent();
  }

  static const String allKey = 'all';
  static const String anyOption = 'any';

  String _query = '';
  String _focusKey;
  final Map<String, String> _filters = {};
  bool _disposed = false;

  String get searchHint;

  String get emptyMessage;

  List<ExerciseFocusItem> get focusItems;

  List<MoveFilterGroup> get filterGroups;

  List<ExerciseGroupItem> get groups;

  String get filterSheetTitle => 'Filters';

  String get query => _query;

  String get focusKey => _focusKey;

  bool get hasQuery => _query.trim().isNotEmpty;

  String filterOf(String groupId) => _filters[groupId] ?? anyOption;

  List<MoveActiveFilter> get activeFilters => [
    for (final group in filterGroups)
      for (final option in group.options)
        if (option.id != anyOption && option.isSelected)
          MoveActiveFilter(groupId: group.id, label: option.label),
  ];

  int get filterCount => _filters.length;

  bool matchesQuery(Iterable<String?> fields) =>
      !hasQuery ||
      fields.any(
        (field) => field != null && ExerciseNameMatcher.finds(field, _query),
      );

  MoveFilterOption optionOf({
    required String groupId,
    required String id,
    required String label,
  }) => MoveFilterOption(
    id: id,
    label: label,
    isSelected: filterOf(groupId) == id,
  );

  void search(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void selectFocus(ExerciseFocusItem item) {
    final key = item.key ?? allKey;
    if (key == _focusKey) return;
    _focusKey = key;
    notifyListeners();
  }

  void selectFilter(String groupId, String optionId) {
    if (filterOf(groupId) == optionId) return;
    if (optionId == anyOption) {
      _filters.remove(groupId);
    } else {
      _filters[groupId] = optionId;
    }
    notifyListeners();
  }

  void clearFilter(String groupId) {
    if (_filters.remove(groupId) == null) return;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
