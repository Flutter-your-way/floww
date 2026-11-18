import 'package:floww/core/calisthenics/models/cal_level.dart';

enum CalStructure { template, weekByWeek }

class CalProgramDay {
  const CalProgramDay({
    required this.programId,
    required this.index,
    required this.label,
    required this.name,
    required this.weekday,
    this.isOptional = false,
  });

  final String programId;
  final int index;
  final String label;
  final String name;
  final int weekday;
  final bool isOptional;
}

class CalProgram {
  const CalProgram({
    required this.id,
    required this.level,
    required this.name,
    required this.tagline,
    required this.weeks,
    required this.sessionsPerWeek,
    required this.sessionLength,
    required this.minMinutes,
    required this.maxMinutes,
    required this.split,
    required this.goal,
    required this.equipment,
    required this.entry,
    required this.exit,
    required this.structure,
    required this.status,
    this.isAddOn = false,
  });

  static const String coursePrefix = 'calisthenics-';
  static const String legacyCoursePrefix = 'calisthenics-l';

  final String id;
  final CalLevel level;
  final String name;
  final String tagline;
  final int weeks;
  final int sessionsPerWeek;
  final String sessionLength;
  final int minMinutes;
  final int maxMinutes;
  final String split;
  final String goal;
  final String equipment;
  final String entry;
  final String exit;
  final CalStructure structure;
  final String status;
  final bool isAddOn;

  String get code => id.replaceAll('-', '').toLowerCase();

  String get courseId => '$coursePrefix${id.toLowerCase()}';

  int get lengthDays => weeks * DateTime.daysPerWeek;

  int get minutes => ((minMinutes + maxMinutes) / 2).round();

  String get fullTitle => '$id · $name';

  bool get isTemplate => structure == CalStructure.template;
}
