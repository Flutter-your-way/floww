import 'package:floww/core/calisthenics/models/cal_level.dart';

class GymProgramDay {
  const GymProgramDay({
    required this.programId,
    required this.index,
    required this.label,
    required this.name,
    required this.weekday,
    required this.totalMinutes,
    required this.warmUpMinutes,
    this.isOptional = false,
    this.isKey = false,
    this.floorMinutes,
  });

  final String programId;
  final int index;
  final String label;
  final String name;
  final int weekday;
  final bool isOptional;
  final bool isKey;
  final double totalMinutes;
  final double warmUpMinutes;
  final double? floorMinutes;
}

class GymProgram {
  const GymProgram({
    required this.id,
    required this.level,
    required this.name,
    required this.tagline,
    required this.weeks,
    required this.daysPerWeek,
    required this.sessionLength,
    required this.minMinutes,
    required this.budgetMinutes,
    required this.split,
    required this.goal,
    required this.equipment,
    required this.entry,
    required this.exit,
    required this.days,
  });

  static const String coursePrefix = 'gym-';

  final String id;
  final CalLevel level;
  final String name;
  final String tagline;
  final int weeks;
  final int daysPerWeek;
  final String sessionLength;
  final int minMinutes;
  final int budgetMinutes;
  final String split;
  final String goal;
  final String equipment;
  final String entry;
  final String exit;
  final List<GymProgramDay> days;

  String get code => id.replaceAll('-', '').toLowerCase();

  String get courseId => '$coursePrefix${id.toLowerCase()}';

  int get lengthDays => weeks * DateTime.daysPerWeek;

  int get minutes => ((minMinutes + budgetMinutes) / 2).round();

  List<GymProgramDay> get trainingDays => [
    for (final day in days)
      if (!day.isOptional) day,
  ];

  GymProgramDay? get optionalDay {
    for (final day in days) {
      if (day.isOptional) return day;
    }
    return null;
  }
}
