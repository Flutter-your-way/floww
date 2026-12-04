import 'package:floww/core/recovery/models/muscle_body_side.dart';
import 'package:floww/core/recovery/models/muscle_group.dart';

class MuscleMapData {
  MuscleMapData._();

  static const Map<MuscleBodySide, Set<MuscleGroup>> visibleGroups = {
    MuscleBodySide.front: {
      MuscleGroup.chest,
      MuscleGroup.shoulders,
      MuscleGroup.biceps,
      MuscleGroup.abdominals,
      MuscleGroup.adductors,
      MuscleGroup.quadriceps,
      MuscleGroup.calves,
    },
    MuscleBodySide.back: {
      MuscleGroup.traps,
      MuscleGroup.back,
      MuscleGroup.shoulders,
      MuscleGroup.triceps,
      MuscleGroup.glutes,
      MuscleGroup.hamstrings,
      MuscleGroup.calves,
    },
  };

  static bool isVisible(MuscleGroup group, MuscleBodySide side) =>
      visibleGroups[side]!.contains(group);
}
