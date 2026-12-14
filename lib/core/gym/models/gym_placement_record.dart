import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_placement.dart';

class GymPlacementRecord {
  const GymPlacementRecord({
    this.level,
    this.testedOn,
    this.values = const {},
    this.lifts = const {},
    this.screens = const {},
  });

  static const GymPlacementRecord empty = GymPlacementRecord();

  final CalLevel? level;
  final DateTime? testedOn;
  final Map<String, double> values;
  final Map<String, GymLiftResult> lifts;
  final Map<GymScreen, bool> screens;

  bool get isTested => testedOn != null;

  Set<GymScreen> get failedScreens => {
    for (final entry in screens.entries)
      if (!entry.value) entry.key,
  };

  Map<String, dynamic> toMap() => {
    'level': ?level?.code,
    'testedOn': ?testedOn,
    'values': values,
    'lifts': {
      for (final entry in lifts.entries)
        entry.key: {
          'loadKg': entry.value.loadKg,
          'reps': entry.value.reps,
          'trainedRecently': entry.value.trainedRecently,
        },
    },
    'screens': {
      for (final entry in screens.entries) entry.key.name: entry.value,
    },
  };

  static GymPlacementRecord fromMap(Map<String, dynamic>? map) {
    if (map == null) return empty;
    final tested = map['testedOn'];
    final values = map['values'];
    final lifts = map['lifts'];
    final screens = map['screens'];
    return GymPlacementRecord(
      level: CalLevel.fromCode(map['level'] as String?),
      testedOn: tested is Timestamp ? tested.toDate() : null,
      values: {
        if (values is Map)
          for (final entry in values.entries)
            if (entry.value is num)
              '${entry.key}': (entry.value as num).toDouble(),
      },
      lifts: {
        if (lifts is Map)
          for (final entry in lifts.entries)
            if (entry.value is Map) '${entry.key}': _liftOf(entry.value as Map),
      },
      screens: {
        if (screens is Map)
          for (final screen in GymScreen.values)
            if (screens[screen.name] case final bool passed) screen: passed,
      },
    );
  }

  static GymLiftResult _liftOf(Map value) => GymLiftResult(
    loadKg: (value['loadKg'] as num? ?? 0).toDouble(),
    reps: (value['reps'] as num? ?? 0).toInt(),
    rpe: GymPlacementRecord.testRpe,
    trainedRecently: value['trainedRecently'] != false,
  );

  static const double testRpe = 8;
}
