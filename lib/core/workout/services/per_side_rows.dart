import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/core/calisthenics/models/cal_entry_key.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/gym/models/gym_entry_key.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';

class PerSideRows {
  const PerSideRows._();

  static const Set<CalUnit> _calUnits = {
    CalUnit.repsPerSide,
    CalUnit.secondsPerSide,
  };

  static bool isPerSide(WorkoutEntryEntity entry) {
    final gymKey = GymEntryKey.parse(entry.id);
    if (gymKey != null) {
      return GymPlanMapper.rowOf(gymKey)?.unit.perSide ?? false;
    }
    final calKey = CalEntryKey.parse(entry.id);
    if (calKey == null) return false;
    final program = CalisthenicsLibrary.programOfCode(calKey.programCode);
    if (program == null) return false;
    final rows = CalisthenicsLibrary.rowsOf(
      program.id,
      calKey.day,
      calKey.week == 0 ? 1 : calKey.week,
    );
    return calKey.seq < rows.length &&
        _calUnits.contains(rows[calKey.seq].unit);
  }
}
