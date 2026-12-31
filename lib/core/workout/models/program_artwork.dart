import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/config/entities/workout_session_entity.dart';
import 'package:floww/core/calisthenics/data/calisthenics_images_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/gym/data/gym_images_data.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/workout/models/program_goal.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';
import 'package:floww/core/workout/services/workout_catalog_data.dart';

class ProgramArtwork {
  ProgramArtwork._();

  static const Map<String, String> _byProgram = {
    'strength-builder': AppImages.programStrengthPhoto,
    'fat-loss-shred': AppImages.programFatLossPhoto,
    'muscle-hypertrophy': AppImages.programHypertrophyPhoto,
    'cardio-base': AppImages.programCardioPhoto,
    'beginner-full-body': AppImages.programFullBodyPhoto,
    'upper-lower-split': AppImages.programSplitPhoto,
    'home-bodyweight': AppImages.programHomePhoto,
    'glute-leg-focus': AppImages.programLegsPhoto,
    'conditioning-express': AppImages.programConditioningPhoto,
    'core-mobility': AppImages.programMobilityPhoto,
    'nyasp-hatha-foundations': AppImages.seatedMeditation,
  };

  static const Map<String, String> _byCourse = {
    'gym-gub-01': AppImages.chestGroupPhoto,
    'gym-gbg-01': AppImages.barbellBackSquat,
    'gym-gbg-02': AppImages.inclineDumbbellPress,
    'gym-gbi-01': AppImages.barbellRow,
    'gym-gbi-02': AppImages.overheadPress,
    'gym-gia-01': AppImages.programSplitPhoto,
    'gym-gia-02': AppImages.dumbbellShoulderPress,
    'gym-gad-01': AppImages.programLegsPhoto,
    'gym-gad-02': AppImages.barbellCurl,
    'calisthenics-ub-01': AppImages.pushUp,
    'calisthenics-ub-02': AppImages.plank,
    'calisthenics-ub-03': AppImages.hangingLegRaise,
    'calisthenics-bg-01': AppImages.invertedRow,
    'calisthenics-bi-01': AppImages.pullUp,
    'calisthenics-ia-01': AppImages.parallelBarDip,
    'calisthenics-ad-01': AppImages.backGroupPhoto,
  };

  static const Map<ProgramGoal, String> _byGoal = {
    ProgramGoal.strength: AppImages.programStrengthPhoto,
    ProgramGoal.muscle: AppImages.programHypertrophyPhoto,
    ProgramGoal.fatLoss: AppImages.programFatLossPhoto,
    ProgramGoal.cardio: AppImages.programCardioPhoto,
    ProgramGoal.home: AppImages.programHomePhoto,
    ProgramGoal.mobility: AppImages.programMobilityPhoto,
  };

  static const Map<ProgramLevel, String> _byLevel = {
    ProgramLevel.allLevels: AppImages.programConditioningPhoto,
    ProgramLevel.beginner: AppImages.programFullBodyPhoto,
    ProgramLevel.intermediate: AppImages.programSplitPhoto,
    ProgramLevel.advanced: AppImages.programLegsPhoto,
  };

  static const List<String> _byCalLevel = [
    AppImages.programHomePhoto,
    AppImages.programHomePhoto,
    AppImages.programFullBodyPhoto,
    AppImages.programSplitPhoto,
    AppImages.programStrengthPhoto,
  ];

  static String ofCalLevel(CalLevel level) =>
      _byCalLevel[(level.order - 1).clamp(0, _byCalLevel.length - 1)];

  static String ofGoal(ProgramGoal goal) =>
      _byGoal[goal] ?? AppImages.programStrengthPhoto;

  static String ofLevel(ProgramLevel level) =>
      _byLevel[level] ?? AppImages.programFullBodyPhoto;

  static String of(WorkoutProgramEntity program) =>
      TrainingContent.programImageOf(program.id) ??
      _byProgram[program.id] ??
      _byProgram[program.basedOn] ??
      _byCourse[program.course] ??
      _byCourse[program.basedOn] ??
      _byGoal[program.goal] ??
      AppImages.programStrengthPhoto;

  static String ofChallenge(WorkoutProgramEntity program) {
    for (final day in program.days.reversed) {
      for (final entry in day.exercises) {
        if (entry.section != WorkoutSectionKind.main) continue;
        final image = WorkoutCatalogData.imageFor(entry.exerciseId);
        if (image != null) return image;
      }
    }
    return of(program);
  }

  static String? ofPlan(WorkoutPlanEntity plan) =>
      _ofEntries(plan.exercises, plan.programId);

  static String? ofSession(WorkoutSessionEntity session) =>
      _ofEntries(session.exercises, session.programId);

  static String? _ofEntries(
    List<WorkoutEntryEntity> entries,
    String? programId,
  ) {
    final gymCover = GymImagesData.coverOf(
      entries.map((exercise) => exercise.exerciseId),
    );
    if (gymCover != null) return gymCover;
    final byProgram = programId == null ? null : _byProgram[programId];
    for (final exercise in entries) {
      if (CalisthenicsImagesData.isStandIn(exercise.exerciseId)) continue;
      final image = WorkoutCatalogData.imageOf(
        exercise.exerciseId,
        exercise.imageUrl,
      );
      if (image != null) return image;
    }
    if (byProgram != null) return byProgram;
    for (final exercise in entries) {
      final image = WorkoutCatalogData.imageOf(
        exercise.exerciseId,
        exercise.imageUrl,
      );
      if (image != null) return image;
    }
    return null;
  }
}
