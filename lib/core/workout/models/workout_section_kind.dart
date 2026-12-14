import 'package:flutter/widgets.dart';
import 'package:floww/config/constants/app_icons.dart';

enum WorkoutSectionKind {
  warmUp('warm-up', AppIcons.skinTemp, 'Warm-up'),
  main('main-exercises', AppIcons.workouts, 'Workout'),
  coolDown('cool-down', AppIcons.flow, 'Cool-down');

  const WorkoutSectionKind(this.id, this.icon, this.title);

  final String id;
  final IconData icon;
  final String title;

  static WorkoutSectionKind fromId(String? id) => values.firstWhere(
    (kind) => kind.id == id,
    orElse: () => WorkoutSectionKind.main,
  );
}

enum WorkoutSectionStatus { completed, active, pending }
