import 'package:flutter/material.dart';

import 'package:floww/config/entities/exercise_video_entity.dart';
import 'package:floww/core/workout/models/add_exercise_view_data.dart';
import 'package:floww/core/workout/models/exercise_info.dart';
import 'package:floww/core/workout/models/muscle_targets_item.dart';
import 'package:floww/core/workout/models/set_type.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';

enum ActiveSetStatus { completed, current, pending }

class WorkoutFinishStat {
  const WorkoutFinishStat({
    required this.label,
    required this.value,
    this.unit,
    this.isClock = false,
  });

  final String label;
  final int value;
  final String? unit;
  final bool isClock;
}

class WorkoutFinishSummary {
  const WorkoutFinishSummary({
    required this.statusLabel,
    required this.title,
    required this.stats,
    required this.flowLabel,
    this.flowValue,
    this.flowDelta,
  });

  final String statusLabel;
  final String title;
  final List<WorkoutFinishStat> stats;
  final String flowLabel;
  final String? flowValue;
  final String? flowDelta;
}

class TodayWorkoutItem {
  const TodayWorkoutItem({
    required this.name,
    required this.icon,
    required this.programLabel,
    required this.stats,
    required this.goalTitle,
    required this.goal,
    required this.insight,
    required this.exerciseCountLabel,
    required this.sections,
    required this.muscles,
    this.statusLabel,
    this.statusIcon,
    this.imageUrl,
  });

  final String? statusLabel;
  final IconData? statusIcon;
  final String? imageUrl;
  final String name;
  final IconData icon;
  final String programLabel;
  final List<WorkoutStatItem> stats;
  final String goalTitle;
  final String goal;
  final String insight;
  final String exerciseCountLabel;
  final List<WorkoutSectionItem> sections;
  final MuscleTargetsItem muscles;
}

class ExerciseInfoSectionItem {
  const ExerciseInfoSectionItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.tone,
    required this.items,
    required this.isExpanded,
    this.emptyMessage,
  });

  final String id;
  final IconData icon;
  final String title;
  final ExerciseInfoTone tone;
  final List<ExerciseInfoItem> items;
  final bool isExpanded;
  final String? emptyMessage;
}

class ActiveSetDotItem {
  const ActiveSetDotItem({
    required this.status,
    required this.label,
    this.badge = '',
    this.loggedIndex,
  });

  final ActiveSetStatus status;
  final String label;
  final String badge;
  final int? loggedIndex;
}

class SetTypeOption {
  const SetTypeOption({
    required this.type,
    required this.label,
    required this.isSelected,
  });

  final SetType type;
  final String label;
  final bool isSelected;
}

class ActiveSetInputItem {
  const ActiveSetInputItem({
    required this.primary,
    required this.reserve,
    this.weight,
  });

  final AddExerciseTargetItem primary;
  final AddExerciseTargetItem? weight;
  final AddExerciseTargetItem reserve;
}

class ActiveExerciseItem {
  const ActiveExerciseItem({
    required this.name,
    required this.targetValue,
    required this.targetLabel,
    required this.setDots,
    required this.input,
    required this.muscles,
    this.imageUrl,
    this.video,
    this.isVideoLoading = false,
    this.supersetLabel,
  });

  final String name;
  final String targetValue;
  final String targetLabel;
  final List<ActiveSetDotItem> setDots;
  final ActiveSetInputItem input;
  final MuscleTargetsItem muscles;
  final String? imageUrl;
  final ExerciseVideo? video;
  final bool isVideoLoading;
  final String? supersetLabel;
}

enum ActiveQueueStatus { done, skipped, current, pending }

class ActiveQueueItem {
  const ActiveQueueItem({
    required this.id,
    required this.name,
    required this.detailLabel,
    required this.status,
    this.groupLabel,
  });

  final String id;
  final String name;
  final String detailLabel;
  final ActiveQueueStatus status;
  final String? groupLabel;
}

class ActiveOptionItem {
  const ActiveOptionItem({
    required this.action,
    required this.icon,
    required this.label,
    this.isEnabled = true,
    this.isDestructive = false,
  });

  final ActiveOptionAction action;
  final IconData icon;
  final String label;
  final bool isEnabled;
  final bool isDestructive;
}

enum ActiveOptionAction {
  technique,
  undoLastSet,
  addSet,
  removeSet,
  swapExercise,
  superset,
  reorder,
  finishEarly,
}

class EditSetItem {
  const EditSetItem({
    required this.title,
    required this.primary,
    required this.reserve,
    required this.typeOptions,
    this.weight,
  });

  final String title;
  final AddExerciseTargetItem primary;
  final AddExerciseTargetItem? weight;
  final AddExerciseTargetItem reserve;
  final List<SetTypeOption> typeOptions;
}

class ActiveWorkoutItem {
  const ActiveWorkoutItem({
    required this.progress,
    required this.exerciseLabel,
    required this.setLabel,
    required this.exercise,
    required this.isResting,
    required this.isSetActive,
    required this.isPaused,
    required this.restSecondsLabel,
    required this.primaryActionLabel,
    required this.canShortenRest,
    this.nextUpLabel,
    this.isTiming = false,
    this.workSecondsLabel = '',
    this.workClockLabel = '',
    this.workProgress = 0,
    this.workAdjustLabel = '',
    this.canShortenWork = false,
    this.setClockLabel = '',
  });

  final double progress;
  final String exerciseLabel;
  final String setLabel;
  final ActiveExerciseItem exercise;
  final bool isResting;
  final bool isSetActive;
  final bool isPaused;
  final String restSecondsLabel;
  final String primaryActionLabel;
  final bool canShortenRest;
  final String? nextUpLabel;
  final bool isTiming;
  final String workSecondsLabel;
  final String workClockLabel;
  final double workProgress;
  final String workAdjustLabel;
  final bool canShortenWork;
  final String setClockLabel;
}
