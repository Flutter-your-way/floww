import 'package:floww/config/constants/app_images.dart';
import 'package:floww/core/calisthenics/models/cal_exercise.dart';
import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';

class CalisthenicsImagesData {
  CalisthenicsImagesData._();

  static const String drillPrefix = 'cal-wu-';

  static bool isStandIn(String id) =>
      CalisthenicsLibrary.exercise(id) != null || id.startsWith(drillPrefix);

  static String? of(String id) {
    final exercise = CalisthenicsLibrary.exercise(id);
    if (exercise != null) return _ofExercise(exercise);
    if (!id.startsWith(drillPrefix)) return null;
    final name = id.substring(drillPrefix.length);
    if (name.contains('breath')) return AppImages.seatedMeditation;
    if (name.contains('cat-cow')) return AppImages.catCow;
    if (name.contains('stretch') || name.contains('pose')) {
      return AppImages.cobraPose;
    }
    if (name.contains('squat')) return AppImages.bodyweightSquat;
    if (name.contains('bridge')) return AppImages.gluteBridge;
    if (name.contains('dead-bug')) return AppImages.deadBug;
    if (name.contains('pull-apart')) return AppImages.bandPullApart;
    if (name.contains('push-up')) return AppImages.pushUp;
    if (name.contains('hang') || name.contains('pull-up')) {
      return AppImages.pullUp;
    }
    for (final (keyword, image) in _drillsByKeyword) {
      if (name.contains(keyword)) return image;
    }
    return null;
  }

  static const List<(String, String)> _drillsByKeyword = [
    ('cobra', AppImages.cobraPose),
    ('supine-twist', AppImages.yogaSuptaMatsyendrasana),
    ('wrist', AppImages.yogaWristAnkleCircles),
    ('shoulder-cars', AppImages.yogaShoulderRolls),
    ('shoulder-extension', AppImages.yogaShoulderRolls),
    ('thoracic', AppImages.catCow),
    ('90-90', AppImages.pigeonPose),
    ('ankle', AppImages.hipFlexorStretch),
    ('external-rotation', AppImages.bandPullApart),
    ('wall-slides', AppImages.bandPullApart),
    ('wall-angels', AppImages.bandPullApart),
    ('y-raise', AppImages.bandPullApart),
    ('lateral-lunge', AppImages.walkingLunges),
    ('hinge', AppImages.romanianDeadlift),
    ('compression', AppImages.hangingLegRaise),
    ('kick-up', AppImages.pikePushUp),
    ('pike', AppImages.pikePushUp),
    ('planche', AppImages.pushUp),
    ('lever', AppImages.pullUp),
    ('flag', AppImages.pullUp),
    ('support-hold', AppImages.parallelBarDip),
    ('hollow', AppImages.deadBug),
    ('plank', AppImages.plank),
    ('crow', AppImages.plank),
    ('pogo', AppImages.burpee),
    ('landing', AppImages.burpee),
    ('jumping-jacks', AppImages.burpee),
    ('main-lift', AppImages.workoutTypeCalisthenicsPhoto),
    ('warm-up-sets', AppImages.workoutTypeCalisthenicsPhoto),
    ('first-skill', AppImages.workoutTypeCalisthenicsPhoto),
    ('easy-movement', AppImages.workoutTypeCalisthenicsPhoto),
  ];

  static String _ofExercise(CalExercise exercise) {
    final name = exercise.name.toLowerCase();
    final sub = exercise.subPattern;
    if (name.contains('dip')) return AppImages.parallelBarDip;
    if (name.contains('pike') ||
        name.contains('handstand') ||
        name.contains('hspu') ||
        sub == 'Handstand' ||
        sub == 'Vertical push') {
      return AppImages.pikePushUp;
    }
    if (sub == 'Planche' || sub == 'Horizontal push') return AppImages.pushUp;
    if (sub == 'Horizontal pull' || name.contains('row')) {
      return AppImages.invertedRow;
    }
    if (const {
      'Vertical pull',
      'Front lever',
      'Back lever',
      'Inverted hang',
      'Bar swings',
      'Human flag',
    }.contains(sub)) {
      return AppImages.pullUp;
    }
    if (sub == 'Squat / lunge' || sub == 'Frontal-plane legs') {
      return name.contains('lunge') ||
              name.contains('step-up') ||
              name.contains('split')
          ? AppImages.walkingLunges
          : AppImages.bodyweightSquat;
    }
    if (sub == 'Hinge / posterior chain') {
      return name.contains('bridge') || name.contains('thrust')
          ? AppImages.gluteBridge
          : AppImages.romanianDeadlift;
    }
    if (sub == 'Calf') return AppImages.standingCalfRaise;
    if (sub == 'Power / plyometric') return AppImages.burpee;
    if (sub == 'Scapular / prehab' || sub == 'Wrist / forearm') {
      return AppImages.bandPullApart;
    }
    if (sub == 'Mobility' || sub == 'Tumbling / rolls') return AppImages.catCow;
    if (sub == 'Compression' || name.contains('l-sit')) {
      return AppImages.hangingLegRaise;
    }
    if (sub == 'Arm balance') return AppImages.plank;
    return switch (exercise.category) {
      CalCategory.core =>
        name.contains('plank')
            ? AppImages.plank
            : name.contains('hanging')
            ? AppImages.hangingLegRaise
            : AppImages.deadBug,
      CalCategory.conditioning => AppImages.burpee,
      CalCategory.pull => AppImages.pullUp,
      CalCategory.push => AppImages.pushUp,
      CalCategory.legs => AppImages.bodyweightSquat,
      _ => AppImages.plank,
    };
  }
}
