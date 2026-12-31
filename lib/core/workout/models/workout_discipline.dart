import 'package:flutter/material.dart';
import 'package:floww/core/gym/services/gym_plan_mapper.dart';

import 'package:floww/config/entities/workout_exercise_entity.dart';
import 'package:floww/config/entities/workout_plan_entity.dart';
import 'package:floww/config/entities/workout_program_entity.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_plan_mapper.dart';
import 'package:floww/core/gym/services/gym_library.dart';
import 'package:floww/core/training_content/services/training_content.dart';
import 'package:floww/core/yoga/data/yoga_postures_data.dart';
import 'package:floww/core/yoga/services/yoga_plan_mapper.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_images.dart';

enum WorkoutDiscipline {
  gym(
    'gym',
    label: 'Gym',
    startLabel: 'Start Workout',
    titleNoun: 'Workout',
    sessionNoun: 'workout',
    sessionsNoun: 'workouts',
    itemNoun: 'exercise',
    itemsNoun: 'exercises',
    unitsNoun: 'sets',
    icon: AppIcons.workouts,
  ),
  calisthenics(
    'calisthenics',
    label: 'Calisthenics',
    startLabel: 'Start Session',
    titleNoun: 'Training',
    sessionNoun: 'session',
    sessionsNoun: 'sessions',
    itemNoun: 'move',
    itemsNoun: 'moves',
    unitsNoun: 'sets',
    icon: AppIcons.stretch,
  ),
  yoga(
    'yoga',
    label: 'Yoga',
    startLabel: 'Start Class',
    titleNoun: 'Practice',
    sessionNoun: 'class',
    sessionsNoun: 'classes',
    itemNoun: 'pose',
    itemsNoun: 'poses',
    unitsNoun: 'holds',
    icon: AppIcons.meditate,
  );

  const WorkoutDiscipline(
    this.id, {
    required this.label,
    required this.startLabel,
    required this.titleNoun,
    required this.sessionNoun,
    required this.sessionsNoun,
    required this.itemNoun,
    required this.itemsNoun,
    required this.unitsNoun,
    required this.icon,
  });

  static const String _answerKey = 'training_type';

  final String id;
  final String label;
  final String startLabel;
  final String titleNoun;
  final String sessionNoun;
  final String sessionsNoun;
  final String itemNoun;
  final String itemsNoun;
  final String unitsNoun;
  final IconData icon;

  String get photo => switch (this) {
    WorkoutDiscipline.gym => AppImages.workoutTypeGymPhoto,
    WorkoutDiscipline.calisthenics => AppImages.workoutTypeCalisthenicsPhoto,
    WorkoutDiscipline.yoga => AppImages.workoutTypeYogaPhoto,
  };

  String countLabel(int count) => '$count ${count == 1 ? itemNoun : itemsNoun}';

  static WorkoutDiscipline? _ofCustomised(WorkoutProgramEntity program) =>
      program.isCustom && program.course == null
      ? _ofId(program.discipline) ?? ofCourse(program.basedOn)
      : null;

  static WorkoutDiscipline? _ofId(String? id) =>
      values.where((discipline) => discipline.id == id).firstOrNull;

  bool matches(WorkoutProgramEntity program) {
    final customised = _ofCustomised(program);
    if (customised != null) return customised == this;
    return switch (this) {
      WorkoutDiscipline.yoga => YogaPlanMapper.isYoga(program.course),
      WorkoutDiscipline.calisthenics =>
        program.isSkill || CalisthenicsPlanMapper.isCourse(program.course),
      WorkoutDiscipline.gym =>
        GymPlanMapper.isCourse(program.course) ||
            (program.course == null && program.isStandard),
    };
  }

  bool lists(WorkoutProgramEntity program) => switch (this) {
    WorkoutDiscipline.gym =>
      GymPlanMapper.isCourse(program.course) ||
          (program.isCustom && matches(program)),
    _ => matches(program),
  };

  bool offers(ExerciseCatalogEntry exercise) =>
      !TrainingContent.hidesExercise(exercise.id) && _offers(exercise);

  bool canAdd(ExerciseCatalogEntry exercise) =>
      !TrainingContent.hidesExercise(exercise.id) &&
      (_offers(exercise) || owns(exercise));

  bool owns(ExerciseCatalogEntry exercise) => switch (this) {
    WorkoutDiscipline.gym => GymLibrary.exercise(exercise.id) != null,
    WorkoutDiscipline.calisthenics =>
      CalisthenicsLibrary.exercise(exercise.id) != null,
    WorkoutDiscipline.yoga => YogaPosturesData.byId(exercise.id) != null,
  };

  bool _offers(ExerciseCatalogEntry exercise) => switch (this) {
    WorkoutDiscipline.gym =>
      exercise.isCustom || GymLibrary.exercise(exercise.id) != null,
    _ => exercise.isAvailable,
  };

  static WorkoutDiscipline ofProgram(WorkoutProgramEntity program) {
    final customised = _ofCustomised(program);
    if (customised != null) return customised;
    if (YogaPlanMapper.isYoga(program.course)) return WorkoutDiscipline.yoga;
    if (program.isSkill || CalisthenicsPlanMapper.isCourse(program.course)) {
      return WorkoutDiscipline.calisthenics;
    }
    return WorkoutDiscipline.gym;
  }

  static WorkoutDiscipline ofPlan(WorkoutPlanEntity plan) =>
      ofEntries(plan.exercises);

  static WorkoutDiscipline ofEntries(List<WorkoutEntryEntity> entries) {
    if (YogaPlanMapper.isClass(entries)) return WorkoutDiscipline.yoga;
    if (CalisthenicsPlanMapper.isEntries(entries) ||
        (entries.isNotEmpty &&
            entries.every(
              (entry) => CalisthenicsLibrary.exercise(entry.exerciseId) != null,
            ))) {
      return WorkoutDiscipline.calisthenics;
    }
    return WorkoutDiscipline.gym;
  }

  static WorkoutDiscipline? ofCourse(String? course) {
    if (YogaPlanMapper.isYoga(course)) return WorkoutDiscipline.yoga;
    if (CalisthenicsLibrary.isCourse(course)) {
      return WorkoutDiscipline.calisthenics;
    }
    if (GymLibrary.isCourse(course)) return WorkoutDiscipline.gym;
    return null;
  }

  static WorkoutDiscipline fromAnswers(Map<String, dynamic> answers) {
    final value = answers[_answerKey];
    final type = switch (value) {
      List(isNotEmpty: true) => value.first.toString(),
      String() => value,
      _ => '',
    }.trim().toLowerCase();
    for (final discipline in values) {
      if (discipline.id == type) return discipline;
    }
    return WorkoutDiscipline.gym;
  }
}
