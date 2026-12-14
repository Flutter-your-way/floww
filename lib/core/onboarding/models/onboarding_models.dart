import 'package:flutter/material.dart';

enum InputType {
  text,
  datePicker,
  timePicker,
  singleSelect,
  multiSelect,
  multiSelectPill,
  cardSelect,
  numberSlider,
  inlineSlider,
  yesNo,
  permission,
  loading,
  summary,
  multiQuestion,
  painAreas,
}

class QuestionOption {
  final String title;
  final String? description;
  final IconData? icon;

  const QuestionOption({required this.title, this.description, this.icon});
}

class OnboardingQuestion {
  final String id;
  final String title;
  final String? subtitle;
  final InputType inputType;
  final List<QuestionOption>? options;
  final List<OnboardingQuestion>? subQuestions;

  final double? min;
  final double? max;
  final String? suffixText;
  final double? initialValue;
  final bool allowsFeet;
  final int minSelections;
  final bool isOptional;
  final bool allowsUnsure;
  final bool isLongText;
  final double step;

  static const String unsureAnswer = 'Not sure';

  const OnboardingQuestion({
    required this.id,
    required this.title,
    this.subtitle,
    required this.inputType,
    this.options,
    this.subQuestions,
    this.min,
    this.max,
    this.suffixText,
    this.initialValue,
    this.allowsFeet = false,
    this.minSelections = 1,
    this.isOptional = false,
    this.allowsUnsure = false,
    this.isLongText = false,
    this.step = 1,
  });
}

class OnboardingPhase {
  final String id;
  final String title;
  final List<OnboardingQuestion> questions;
  final int chapter;

  const OnboardingPhase({
    required this.id,
    required this.title,
    required this.questions,
    this.chapter = 0,
  });
}

enum BlueprintTargetKind {
  calories,
  proteinG,
  waterMl,
  sleepHours,
  stepsTarget,
}

class BlueprintTarget {
  const BlueprintTarget({
    required this.kind,
    required this.label,
    required this.unit,
    required this.value,
    required this.canDecrease,
    required this.canIncrease,
    required this.why,
  });

  final BlueprintTargetKind kind;
  final String label;
  final String unit;
  final String value;
  final bool canDecrease;
  final bool canIncrease;
  final String why;
}

class BlueprintProgram {
  const BlueprintProgram({required this.title, required this.detail});

  final String title;
  final String detail;
}
