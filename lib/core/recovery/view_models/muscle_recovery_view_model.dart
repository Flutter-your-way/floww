import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/recovery/models/anatomy_mesh.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';
import 'package:floww/core/recovery/models/muscle_recovery_item.dart';
import 'package:floww/core/recovery/models/muscle_recovery_status.dart';
import 'package:floww/core/recovery/services/muscle_map_data.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';

class MuscleRecoveryViewModel extends ChangeNotifier {
  MuscleRecoveryViewModel(this._recoveryService, this._mapService) {
    _load();
  }

  final MuscleRecoveryService _recoveryService;
  final MuscleMapService _mapService;

  final Map<MuscleGroup, MuscleRecoveryItem> _itemsByGroup = {};
  List<MuscleRecoveryItem> _items = const [];
  StreamSubscription<MuscleRecoverySnapshot>? _subscription;
  DateTime? _lastWorkoutAt;
  bool _mapLoaded = false;
  bool _hasSnapshot = false;
  bool _disposed = false;

  MuscleBodySide _side = MuscleBodySide.front;
  MuscleGroup? _selectedGroup;
  MuscleRecoveryStatus? _filter;

  bool get isReady => _mapLoaded && _hasSnapshot;

  List<MuscleRecoveryItem> get items => _items;

  MuscleBodySide get side => _side;

  MuscleRecoveryStatus? get filter => _filter;

  MuscleRecoveryItem? get selected => _itemsByGroup[_selectedGroup];

  AnatomyMesh? get mesh => _mapService.mesh;

  Map<MuscleGroup, MuscleRecoveryStatus> get statuses => {
    for (final item in _items) item.group: item.status,
  };

  List<MuscleRecoveryItem> get filteredItems {
    final filter = _filter;
    if (filter == null) return _items;
    return _items.where((item) => item.status == filter).toList();
  }

  int countOf(MuscleRecoveryStatus status) =>
      _items.where((item) => item.status == status).length;

  MuscleRecoveryItem? itemOf(MuscleGroup group) => _itemsByGroup[group];

  String get lastWorkoutLabel {
    final lastWorkoutAt = _lastWorkoutAt;
    if (lastWorkoutAt == null) return 'No Workout Logged Yet';

    final elapsed = DateTime.now().difference(lastWorkoutAt);
    if (elapsed.inMinutes < 1) return 'Moments Since Last Workout';
    if (elapsed.inHours < 1) {
      return '${_plural(elapsed.inMinutes, 'Minute')} Since Last Workout';
    }
    if (elapsed.inDays < 1) {
      return '${_plural(elapsed.inHours, 'Hour')} Since Last Workout';
    }
    return '${_plural(elapsed.inDays, 'Day')} Since Last Workout';
  }

  String subtitleOf(MuscleRecoveryItem item) {
    final lastTrainedAt = item.lastTrainedAt;
    if (lastTrainedAt == null) return 'No recent exercises';
    return AppDateUtils.relativeDay(lastTrainedAt);
  }

  void selectSide(MuscleBodySide side) {
    if (_side == side) return;
    _side = side;
    _selectDefault();
    notifyListeners();
  }

  void faceSide(MuscleBodySide side) {
    if (_side == side) return;
    _side = side;
    notifyListeners();
  }

  void selectGroup(MuscleGroup group) {
    if (_selectedGroup == group) return;
    _selectedGroup = group;
    notifyListeners();
  }

  void setFilter(MuscleRecoveryStatus? filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void _selectDefault() {
    MuscleRecoveryItem? weakest;
    for (final group in MuscleMapData.visibleGroups[_side]!) {
      final item = _itemsByGroup[group];
      if (item == null) continue;
      if (weakest == null || item.percent < weakest.percent) weakest = item;
    }
    _selectedGroup = weakest?.group;
  }

  Future<void> _load() async {
    _subscription = _recoveryService.watch().listen(
      _apply,
      onError: (Object error) =>
          debugPrint('muscle recovery watch failed: $error'),
    );
    await _mapService.load();
    _mapLoaded = true;
    notifyListeners();
  }

  void _apply(MuscleRecoverySnapshot snapshot) {
    _hasSnapshot = true;
    _items = snapshot.items;
    _lastWorkoutAt = snapshot.lastWorkoutAt;
    _itemsByGroup
      ..clear()
      ..addEntries(_items.map((item) => MapEntry(item.group, item)));
    if (_selectedGroup == null || _itemsByGroup[_selectedGroup] == null) {
      _selectDefault();
    }
    notifyListeners();
  }

  static String _plural(int value, String unit) =>
      '$value ${value == 1 ? unit : '${unit}s'}';

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
