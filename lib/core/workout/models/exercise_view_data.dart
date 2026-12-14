import 'package:flutter/widgets.dart';

import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/core/workout/models/active_workout_view_data.dart';
import 'package:floww/core/workout/models/exercise.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';

enum ExerciseScope {
  all('All'),
  saved('Starred'),
  trained('Done before'),
  custom('Custom');

  const ExerciseScope(this.label);

  final String label;
}

enum ExerciseFocusKind { starred, all, muscle, category }

enum ExerciseFilterKind { equipment, scope }

class ExerciseFocusItem {
  const ExerciseFocusItem({
    required this.kind,
    required this.label,
    required this.icon,
    required this.isSelected,
    this.group,
    this.key,
    this.imageUrl,
    this.badge,
  });

  final ExerciseFocusKind kind;
  final String label;
  final IconData icon;
  final bool isSelected;
  final MuscleGroup? group;
  final String? key;
  final String? imageUrl;
  final String? badge;
}

class ExerciseActiveFilter {
  const ExerciseActiveFilter({required this.kind, required this.label});

  final ExerciseFilterKind kind;
  final String label;
}

class ExerciseRowItem {
  const ExerciseRowItem({
    required this.id,
    required this.name,
    required this.detailLabel,
    required this.isCustom,
    required this.isSaved,
    this.imageUrl,
    this.badge,
    this.isCautioned = false,
  });

  final String id;
  final String name;
  final String detailLabel;
  final bool isCustom;
  final bool isSaved;
  final String? imageUrl;
  final String? badge;
  final bool isCautioned;
}

class ExerciseGroupItem {
  const ExerciseGroupItem({
    required this.id,
    required this.title,
    required this.countLabel,
    required this.exercises,
    this.subtitle,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String countLabel;
  final List<ExerciseRowItem> exercises;
}

class ExerciseDetailItem {
  const ExerciseDetailItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.stats,
    required this.targetLabel,
    required this.muscles,
    required this.sections,
    required this.isSaved,
    required this.isCustom,
    this.imageUrl,
    this.video,
    this.isVideoLoading = false,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<WorkoutStatItem> stats;
  final String targetLabel;
  final List<MuscleFocusEntry> muscles;
  final List<ExerciseInfoSectionItem> sections;
  final bool isSaved;
  final bool isCustom;
  final String? imageUrl;
  final ExerciseVideo? video;
  final bool isVideoLoading;
}
