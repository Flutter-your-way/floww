import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/core/gym/services/gym_catalog.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/workout/models/muscle_group_artwork.dart';
import 'package:floww/core/training_content/services/training_content.dart';

class GymImagesData {
  GymImagesData._();

  static const List<(String, String)> _byName = [
    ('rower', AppImages.rowingMachine),
    ('easy walk', AppImages.treadmillIntervals),
    ('jog', AppImages.treadmillIntervals),
    ('intervals', AppImages.treadmillIntervals),
    ('couch stretch', AppImages.hipFlexorStretch),
    ('hip flexor', AppImages.hipFlexorStretch),
    ('hamstring stretch', AppImages.hamstringStretch),
    ('leg swing', AppImages.hamstringStretch),
    ('glute stretch', AppImages.pigeonPose),
    ('90/90', AppImages.pigeonPose),
    ('lat stretch', AppImages.childsPose),
    ('chest stretch', AppImages.cobraPose),
    ('stretch', AppImages.hamstringStretch),
    ('cat-cow', AppImages.catCow),
    ('thoracic', AppImages.catCow),
    ('ankle', AppImages.hipFlexorStretch),
    ('rear delt', AppImages.facePull),
    ('reverse pec', AppImages.facePull),
    ('face pull', AppImages.facePull),
    ('pull-apart', AppImages.bandPullApart),
    ('external rotation', AppImages.bandPullApart),
    ('wall angel', AppImages.bandPullApart),
    ('shoulder car', AppImages.bandPullApart),
    ('dip', AppImages.parallelBarDip),
    ('push-up', AppImages.pushUp),
    ('lateral raise', AppImages.lateralRaise),
    ('pec deck', AppImages.cableChestFly),
    ('fly', AppImages.cableChestFly),
    ('dumbbell shoulder press', AppImages.dumbbellShoulderPress),
    ('shoulder press', AppImages.overheadPress),
    ('overhead press', AppImages.overheadPress),
    ('push press', AppImages.overheadPress),
    ('landmine', AppImages.overheadPress),
    ('pulldown', AppImages.latPulldown),
    ('pullover', AppImages.latPulldown),
    ('pull-up', AppImages.pullUp),
    ('dead hang', AppImages.pullUp),
    ('inverted row', AppImages.invertedRow),
    ('cable row', AppImages.seatedCableRow),
    ('machine row', AppImages.seatedCableRow),
    ('dumbbell row', AppImages.dumbbellRow),
    ('row', AppImages.barbellRow),
    ('sliding leg curl', AppImages.gluteBridge),
    ('nordic', AppImages.gluteBridge),
    ('leg curl', AppImages.legExtension),
    ('hammer curl', AppImages.hammerCurl),
    ('curl', AppImages.barbellCurl),
    ('pushdown', AppImages.tricepsPushdown),
    ('skull crusher', AppImages.tricepsPushdown),
    ('leg extension', AppImages.legExtension),
    ('back extension', AppImages.romanianDeadlift),
    ('extension', AppImages.tricepsPushdown),
    ('incline', AppImages.inclineDumbbellPress),
    ('bench press', AppImages.barbellBenchPress),
    ('chest press', AppImages.barbellBenchPress),
    ('goblet', AppImages.gobletSquat),
    ('leg press', AppImages.legPress),
    ('hack squat', AppImages.legPress),
    ('lunge', AppImages.walkingLunges),
    ('split squat', AppImages.walkingLunges),
    ('step-up', AppImages.walkingLunges),
    ('back squat', AppImages.barbellBackSquat),
    ('front squat', AppImages.barbellBackSquat),
    ('squat', AppImages.bodyweightSquat),
    ('swing', AppImages.kettlebellSwing),
    ('deadlift', AppImages.romanianDeadlift),
    ('hinge', AppImages.romanianDeadlift),
    ('pull-through', AppImages.romanianDeadlift),
    ('bridge', AppImages.gluteBridge),
    ('hip thrust', AppImages.gluteBridge),
    ('abduction', AppImages.gluteBridge),
    ('lateral walk', AppImages.gluteBridge),
    ('calf', AppImages.standingCalfRaise),
    ('tibialis', AppImages.standingCalfRaise),
    ('dead bug', AppImages.deadBug),
    ('plank', AppImages.plank),
    ('hanging', AppImages.hangingLegRaise),
    ('ab wheel', AppImages.plank),
    ('box jump', AppImages.burpee),
    ('landing', AppImages.burpee),
    ('pogo', AppImages.burpee),
    ('medicine ball', AppImages.burpee),
    ('main lift', AppImages.programStrengthPhoto),
    ('walk', AppImages.treadmillIntervals),
  ];

  static final ContentCache<Map<String, String>> _images = ContentCache(
    () => {for (final entry in GymCatalog.entries) entry.id: _resolve(entry)},
  );

  static String? of(String id) => _images.value[id];

  static String? coverOf(Iterable<String> exerciseIds) {
    String? fallback;
    for (final id in exerciseIds) {
      final exercise = GymLibrary.exercise(id);
      if (exercise == null) continue;
      if (exercise.pattern.isHard) return _images.value[id];
      fallback ??= _images.value[id];
    }
    return fallback;
  }

  static String _resolve(ExerciseCatalogEntry entry) {
    final name = entry.name.toLowerCase();
    for (final (keyword, image) in _byName) {
      if (name.contains(keyword)) return image;
    }
    return entry.group.photo;
  }
}
