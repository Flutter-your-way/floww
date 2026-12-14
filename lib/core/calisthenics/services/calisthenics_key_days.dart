import 'package:floww/core/calisthenics/models/cal_program.dart';
import 'package:floww/core/calisthenics/models/calisthenics_profile.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_skill_slots.dart';

class CalisthenicsKeyDays {
  const CalisthenicsKeyDays._();

  static const int keyDayCount = 2;

  static const Map<String, List<int>> _defaults = {
    'UB-01': [1, 3],
    'UB-02': [1, 3],
    'UB-03': [1, 3],
    'UB-04': [1, 2],
    'BG-01': [1, 3],
    'BI-01': [1, 3],
    'IA-01': [1, 2],
    'AD-01': [1, 2],
  };

  static Set<int> of(
    CalProgram program,
    CalisthenicsProfile profile,
    int week,
  ) {
    final primary = profile.activePrimary;
    if (primary != null) {
      final days = <int>{};
      final choices = CalisthenicsSkillSlots.planWeek(program, week, profile);
      for (final entry in choices.entries) {
        if (entry.value.skillId != primary || entry.value.isDropped) continue;
        final day = int.tryParse(entry.key.split('-').first);
        if (day != null) days.add(day);
      }
      if (days.length >= keyDayCount) return days.take(keyDayCount).toSet();
    }
    final defaults = _defaults[program.id];
    if (defaults != null) return defaults.toSet();
    final days = CalisthenicsLibrary.trainingDaysOf(program.id);
    return {for (final day in days.take(keyDayCount)) day.index};
  }
}
