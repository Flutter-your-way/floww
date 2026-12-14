import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/gym/services/gym_volume.dart';

class CalisthenicsVolume {
  const CalisthenicsVolume._();

  static const Map<String, Map<CalPattern, GymVolumeRange>> ranges = {
    'UB-01': {
      CalPattern.push: GymVolumeRange(6, 12),
      CalPattern.pull: GymVolumeRange(6, 12),
      CalPattern.legs: GymVolumeRange(8, 16),
      CalPattern.core: GymVolumeRange(6, 18),
    },
    'BG-01': {
      CalPattern.push: GymVolumeRange(8, 16),
      CalPattern.pull: GymVolumeRange(8, 16),
      CalPattern.legs: GymVolumeRange(8, 18),
      CalPattern.core: GymVolumeRange(6, 18),
    },
    'BI-01': {
      CalPattern.push: GymVolumeRange(10, 18),
      CalPattern.pull: GymVolumeRange(10, 18),
      CalPattern.legs: GymVolumeRange(12, 24),
      CalPattern.core: GymVolumeRange(6, 18),
    },
    'IA-01': {
      CalPattern.push: GymVolumeRange(12, 20),
      CalPattern.pull: GymVolumeRange(12, 20),
      CalPattern.legs: GymVolumeRange(14, 22),
      CalPattern.core: GymVolumeRange(6, 18),
    },
    'AD-01': {
      CalPattern.push: GymVolumeRange(12, 26),
      CalPattern.pull: GymVolumeRange(12, 26),
      CalPattern.legs: GymVolumeRange(14, 22),
      CalPattern.core: GymVolumeRange(6, 18),
    },
    'UB-04': {
      CalPattern.legs: GymVolumeRange(8, 16),
      CalPattern.core: GymVolumeRange(6, 18),
    },
  };

  static Map<CalPattern, int> weeklySetsOf(CalProgram program) {
    final sets = <CalPattern, int>{};
    for (final day in CalisthenicsLibrary.trainingDaysOf(program.id)) {
      for (final row in CalisthenicsLibrary.rowsOf(program.id, day.index, 1)) {
        if (!row.pattern.isHardSet) continue;
        sets[row.pattern] = (sets[row.pattern] ?? 0) + row.sets;
      }
    }
    return sets;
  }

  static List<String> warningsOf(CalProgram program) {
    final table = ranges[program.id];
    if (table == null) return const [];
    final sets = weeklySetsOf(program);
    final warnings = <String>[
      for (final entry in table.entries)
        if (!entry.value.contains(sets[entry.key] ?? 0))
          '${entry.key.label}: ${sets[entry.key] ?? 0} hard sets a week, '
              'outside ${entry.value.min}–${entry.value.max}.',
    ];
    final push = sets[CalPattern.push] ?? 0;
    final pull = sets[CalPattern.pull] ?? 0;
    if (pull < push) {
      warnings.add('Pull sets ($pull) fall under push sets ($push).');
    }
    return warnings;
  }
}
