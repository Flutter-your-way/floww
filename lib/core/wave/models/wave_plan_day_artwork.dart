import 'package:floww/config/constants/app_images.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/muscle_group_artwork.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class WavePlanDayArtwork {
  WavePlanDayArtwork._();

  static const Map<String, MuscleGroup> _groups = {
    'upper': MuscleGroup.chest,
    'push': MuscleGroup.chest,
    'chest': MuscleGroup.chest,
    'pull': MuscleGroup.back,
    'back': MuscleGroup.back,
    'lower': MuscleGroup.legs,
    'leg': MuscleGroup.legs,
    'glute': MuscleGroup.legs,
    'quad': MuscleGroup.legs,
    'hamstring': MuscleGroup.legs,
    'calves': MuscleGroup.legs,
    'shoulder': MuscleGroup.shoulders,
    'arm': MuscleGroup.arms,
    'bicep': MuscleGroup.arms,
    'tricep': MuscleGroup.arms,
    'core': MuscleGroup.core,
    'cardio': MuscleGroup.cardio,
    'conditioning': MuscleGroup.cardio,
    'mobility': MuscleGroup.other,
  };

  static const String _fullBody = 'full body';

  static String of(String name, WorkoutDiscipline discipline) {
    if (discipline == WorkoutDiscipline.yoga) return discipline.photo;
    final text = name.toLowerCase();
    if (text.contains(_fullBody)) return AppImages.programFullBodyPhoto;

    MuscleGroup? first;
    var position = text.length;
    for (final MapEntry(:key, :value) in _groups.entries) {
      final index = text.indexOf(key);
      if (index < 0 || index >= position) continue;
      position = index;
      first = value;
    }
    return first?.photo ?? discipline.photo;
  }
}
