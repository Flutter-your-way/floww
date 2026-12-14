import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/models/gym_program.dart';
import 'package:floww/core/gym/models/gym_session_row.dart';
import 'package:floww/core/gym/models/gym_taxonomy.dart';
import 'package:floww/core/gym/services/gym_library.dart';

class GymVolumeRange {
  const GymVolumeRange(this.min, this.max);

  final int min;
  final int max;

  bool contains(int sets) => sets >= min && sets <= max;
}

class GymVolume {
  const GymVolume._();

  static const int maxBoostRows = 2;
  static const Set<GymBlock> _countedBlocks = {
    GymBlock.strength,
    GymBlock.accessory,
    GymBlock.core,
    GymBlock.grip,
    GymBlock.power,
  };

  static const Map<String, List<GymVolumeRange>> _ranges = {
    'Chest': _large,
    'Back': _large,
    'Quads': _large,
    'Hamstrings & glutes': _large,
    'Shoulders': [
      GymVolumeRange(2, 6),
      GymVolumeRange(3, 9),
      GymVolumeRange(6, 12),
      GymVolumeRange(6, 14),
      GymVolumeRange(8, 16),
    ],
    'Rear delts': [
      GymVolumeRange(0, 4),
      GymVolumeRange(2, 6),
      GymVolumeRange(2, 8),
      GymVolumeRange(3, 10),
      GymVolumeRange(4, 12),
    ],
    'Biceps': _arms,
    'Triceps': _arms,
    'Calves': [
      GymVolumeRange(0, 4),
      GymVolumeRange(2, 6),
      GymVolumeRange(3, 8),
      GymVolumeRange(4, 10),
      GymVolumeRange(4, 12),
    ],
    'Forearms': _minor,
    'Lower back': _minor,
    'Core': [
      GymVolumeRange(4, 10),
      GymVolumeRange(4, 10),
      GymVolumeRange(4, 12),
      GymVolumeRange(4, 12),
      GymVolumeRange(4, 12),
    ],
  };

  static const List<GymVolumeRange> _large = [
    GymVolumeRange(4, 9),
    GymVolumeRange(6, 12),
    GymVolumeRange(8, 15),
    GymVolumeRange(10, 18),
    GymVolumeRange(12, 20),
  ];

  static const List<GymVolumeRange> _arms = [
    GymVolumeRange(0, 4),
    GymVolumeRange(2, 6),
    GymVolumeRange(3, 9),
    GymVolumeRange(4, 12),
    GymVolumeRange(6, 14),
  ];

  static const List<GymVolumeRange> _minor = [
    GymVolumeRange(0, 6),
    GymVolumeRange(0, 6),
    GymVolumeRange(0, 6),
    GymVolumeRange(0, 6),
    GymVolumeRange(0, 6),
  ];

  static const Map<String, Set<String>> focusGroups = {
    'Chest': {'Chest'},
    'Back': {'Back'},
    'Shoulders': {'Shoulders', 'Rear delts'},
    'Arms': {'Biceps', 'Triceps'},
    'Legs': {'Quads', 'Hamstrings & glutes', 'Calves'},
    'Glutes': {'Hamstrings & glutes'},
    'Core': {'Core'},
  };

  static GymVolumeRange? rangeOf(String muscle, CalLevel level) {
    final ranges = _ranges[muscle];
    if (ranges == null) return null;
    final index = (level.order - 1).clamp(0, ranges.length - 1);
    return ranges[index];
  }

  static bool counts(GymSessionRow row) =>
      _countedBlocks.contains(row.block) && _ranges.containsKey(row.muscle);

  static Map<String, int> weeklySetsOf(GymProgram program) {
    final sets = <String, int>{};
    for (final day in program.trainingDays) {
      for (final row in GymLibrary.rowsOf(program.id, day.index)) {
        if (!counts(row)) continue;
        sets[row.muscle] = (sets[row.muscle] ?? 0) + row.sets;
      }
    }
    return sets;
  }

  static List<String> warningsOf(GymProgram program) {
    final warnings = <String>[];
    for (final entry in weeklySetsOf(program).entries) {
      final range = rangeOf(entry.key, program.level);
      if (range == null || range.contains(entry.value)) continue;
      warnings.add(
        '${entry.key}: ${entry.value} hard sets a week, outside '
        '${range.min}–${range.max} for ${program.level.title}.',
      );
    }
    return warnings;
  }

  static Set<String> boostedRowsOf(GymProgram program, List<String> focus) {
    final muscles = {for (final group in focus) ...?focusGroups[group]};
    if (muscles.isEmpty) return const {};
    final weekly = weeklySetsOf(program);
    final added = <String, int>{};
    final keys = <String>{};
    for (final muscle in muscles) {
      final range = rangeOf(muscle, program.level);
      if (range == null) continue;
      var rows = 0;
      for (final day in program.trainingDays) {
        final dayRows = GymLibrary.rowsOf(program.id, day.index);
        for (var seq = 0; seq < dayRows.length; seq++) {
          final row = dayRows[seq];
          if (rows >= maxBoostRows) break;
          if (row.block != GymBlock.accessory || row.muscle != muscle) {
            continue;
          }
          final next = (weekly[muscle] ?? 0) + (added[muscle] ?? 0) + 1;
          if (next > range.max) break;
          added[muscle] = (added[muscle] ?? 0) + 1;
          keys.add(rowKeyOf(day.index, seq));
          rows++;
        }
      }
    }
    return keys;
  }

  static String rowKeyOf(int day, int seq) => '$day|$seq';
}
