import 'package:floww/core/calisthenics/models/cal_reference.dart';

class CalReadinessItem {
  const CalReadinessItem({
    required this.name,
    required this.unit,
    required this.minimum,
    required this.why,
  });

  final String name;
  final String unit;
  final double minimum;
  final String why;
}

class CalGuideStage {
  const CalGuideStage({
    required this.name,
    required this.stage,
    required this.level,
    required this.prescription,
    required this.rest,
    required this.weeks,
    required this.advanceWhen,
    required this.cues,
  });

  final String name;
  final int stage;
  final String level;
  final String prescription;
  final int rest;
  final String weeks;
  final String advanceWhen;
  final String cues;
}

class CalGuideItem {
  const CalGuideItem({
    required this.name,
    required this.prescription,
    required this.note,
    required this.rest,
  });

  final String name;
  final String prescription;
  final String note;
  final int rest;
}

class CalGuideSession {
  const CalGuideSession({required this.title, required this.items});

  final String title;
  final List<CalGuideItem> items;
}

class CalGuideWeek {
  const CalGuideWeek({
    required this.label,
    required this.sets,
    required this.seconds,
    required this.effort,
    required this.note,
  });

  final String label;
  final int sets;
  final int seconds;
  final String effort;
  final String note;

  int get totalSeconds => sets * seconds;
}

class CalGuideRow {
  const CalGuideRow(this.first, this.second, this.third);

  final String first;
  final String second;
  final String third;
}

class CalGuide {
  const CalGuide({
    required this.skillId,
    required this.title,
    required this.intro,
    required this.overview,
    required this.readiness,
    required this.readinessNote,
    required this.ladder,
    required this.ladderNote,
    required this.microcycle,
    required this.wave,
    required this.waveNote,
    required this.support,
    required this.troubleshooting,
    required this.safety,
    required this.faq,
  });

  static const double readinessShare = 0.8;

  final String skillId;
  final String title;
  final String intro;
  final List<CalTextPair> overview;
  final List<CalReadinessItem> readiness;
  final String readinessNote;
  final List<CalGuideStage> ladder;
  final String ladderNote;
  final List<CalGuideSession> microcycle;
  final List<CalGuideWeek> wave;
  final String waveNote;
  final List<CalGuideRow> support;
  final List<CalGuideRow> troubleshooting;
  final List<String> safety;
  final List<CalTextPair> faq;
}
