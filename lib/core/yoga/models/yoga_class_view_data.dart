import 'package:flutter/widgets.dart';

import 'package:floww/config/entities/exercise_video_entity.dart';

class YogaStepItem {
  const YogaStepItem({
    required this.position,
    required this.count,
    required this.counterLabel,
    required this.title,
    required this.instruction,
  });

  final int position;
  final int count;
  final String counterLabel;
  final String title;
  final String instruction;
}

class YogaGuidanceItem {
  const YogaGuidanceItem({
    required this.icon,
    required this.label,
    required this.text,
  });

  final IconData icon;
  final String label;
  final String text;
}

class YogaNextUpItem {
  const YogaNextUpItem({
    required this.title,
    required this.detail,
    this.imageUrl,
  });

  final String title;
  final String detail;
  final String? imageUrl;
}

class YogaClassItem {
  const YogaClassItem({
    required this.postureId,
    required this.sectionFills,
    required this.sectionTitle,
    required this.sectionRange,
    required this.poseName,
    required this.imageUrl,
    required this.repeatLabel,
    required this.holdLabel,
    required this.holdTargetLabel,
    required this.holdProgress,
    required this.isTransition,
    required this.transitionLabel,
    required this.nextUpLabel,
    this.nextUp,
    required this.guidance,
    required this.progress,
    required this.poseCounterLabel,
    required this.sectionLabel,
    required this.primaryLabel,
    required this.isPaused,
    this.sanskritName,
    this.video,
    this.isVideoLoading = false,
    this.step,
  });

  final String postureId;
  final List<double> sectionFills;
  final String sectionTitle;
  final String sectionRange;
  final String poseName;
  final String? sanskritName;
  final String imageUrl;
  final ExerciseVideo? video;
  final bool isVideoLoading;
  final String repeatLabel;
  final String holdLabel;
  final String holdTargetLabel;
  final double holdProgress;
  final bool isTransition;
  final String transitionLabel;
  final String nextUpLabel;
  final YogaNextUpItem? nextUp;
  final List<YogaGuidanceItem> guidance;
  final double progress;
  final String poseCounterLabel;
  final String sectionLabel;
  final String primaryLabel;
  final bool isPaused;
  final YogaStepItem? step;
}
