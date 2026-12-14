import 'dart:math' as math;

import 'package:floww/config/utils/dates/app_date_utils.dart';

class StartDose {
  const StartDose({
    required this.dose,
    this.foundationBlock = false,
    this.startedAt,
  });

  static const StartDose none = StartDose(dose: 1);

  static const String doseKey = 'week1_dose';
  static const String foundationKey = 'foundation_block';
  static const String startedKey = 'onboarded_at';
  static const double foundationDose = 0.6;
  static const int _foundationWeeks = 2;

  final double dose;
  final bool foundationBlock;
  final DateTime? startedAt;

  factory StartDose.fromAnswers(Map<String, dynamic> answers) {
    final dose = answers[doseKey];
    final started = answers[startedKey];
    return StartDose(
      dose: dose is num ? dose.toDouble().clamp(0.1, 1) : 1,
      foundationBlock: answers[foundationKey] == true,
      startedAt: started is DateTime
          ? started
          : started is String
          ? DateTime.tryParse(started)
          : null,
    );
  }

  int get weeks => foundationBlock ? _foundationWeeks : 1;

  bool appliesTo(int week, DateTime date) {
    if (dose >= 1 || week > weeks) return false;
    final since = startedAt;
    if (since == null) return true;
    final days = AppDateUtils.daysBetween(since, date);
    return days >= 0 && days < (weeks + 1) * DateTime.daysPerWeek;
  }

  double multiplierFor(int week, DateTime date, double programMultiplier) =>
      appliesTo(week, date)
      ? math.min(dose, programMultiplier)
      : programMultiplier;

  int setsFor(int sets, int week, DateTime date) {
    if (!appliesTo(week, date)) return sets;
    return math.max(1, (sets * dose).round());
  }
}
