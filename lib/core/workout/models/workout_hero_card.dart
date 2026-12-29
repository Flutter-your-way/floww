import 'package:flutter/widgets.dart';

enum WorkoutHeroTarget { program, goal, level, skill, waveBuild, waveChat }

enum WorkoutHeroRailStyle { tall, wide }

class WorkoutHeroCardItem {
  const WorkoutHeroCardItem({
    required this.id,
    required this.target,
    required this.title,
    required this.imageUrl,
    this.eyebrow,
    this.bolts = 0,
    this.subtitle,
    this.metaLabel,
    this.metaIcon,
    this.badgeLabel,
    this.isCurrent = false,
    this.isLocked = false,
    this.isDone = false,
  });

  static const int maxBolts = 3;

  bool get isWave =>
      target == WorkoutHeroTarget.waveBuild ||
      target == WorkoutHeroTarget.waveChat;

  final String id;
  final WorkoutHeroTarget target;
  final String title;
  final String? imageUrl;
  final String? eyebrow;
  final int bolts;
  final String? subtitle;
  final String? metaLabel;
  final IconData? metaIcon;
  final String? badgeLabel;
  final bool isCurrent;
  final bool isLocked;
  final bool isDone;
}

class WorkoutHeroRailItem {
  const WorkoutHeroRailItem({
    required this.id,
    required this.title,
    required this.cards,
    this.subtitle,
    this.style = WorkoutHeroRailStyle.tall,
  });

  final String id;
  final String title;
  final String? subtitle;
  final List<WorkoutHeroCardItem> cards;
  final WorkoutHeroRailStyle style;
}

class ProgramPromptChoice {
  const ProgramPromptChoice({required this.card, required this.actionLabel});

  final WorkoutHeroCardItem card;
  final String actionLabel;
}

class ProgramPromptItem {
  const ProgramPromptItem({
    required this.id,
    required this.title,
    required this.choices,
    this.errorMessage,
  });

  final String id;
  final String title;
  final List<ProgramPromptChoice> choices;
  final String? errorMessage;
}

class DisciplineSessionItem {
  const DisciplineSessionItem({
    required this.id,
    required this.title,
    required this.metaLabel,
    this.isActive = false,
  });

  final String id;
  final String title;
  final String metaLabel;
  final bool isActive;
}

class DisciplineTodayItem {
  const DisciplineTodayItem({
    required this.title,
    required this.message,
    required this.planActionLabel,
    required this.sessions,
    required this.rails,
  });

  final String title;
  final String message;
  final String planActionLabel;
  final List<DisciplineSessionItem> sessions;
  final List<WorkoutHeroRailItem> rails;
}
