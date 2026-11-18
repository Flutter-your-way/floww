import 'package:floww/core/calisthenics/models/cal_taxonomy.dart';

class CalPeriodWeek {
  const CalPeriodWeek({
    required this.programId,
    required this.week,
    required this.phase,
    required this.multiplier,
    required this.effectiveSets,
    required this.effort,
    required this.note,
  });

  final String programId;
  final int week;
  final String phase;
  final double multiplier;
  final int effectiveSets;
  final String effort;
  final String note;

  bool get isDeload => phase.toLowerCase().contains('deload');

  bool get isTest => phase.toLowerCase().contains('test');

  int get percent => (multiplier * 100).round();

  int setsFor(int sets) {
    final scaled = (sets * multiplier).round();
    return scaled < 1 ? 1 : scaled;
  }
}

class CalCalendarDay {
  const CalCalendarDay({
    required this.programId,
    required this.day,
    required this.estMinutes,
    required this.budgetMinutes,
    required this.weekday,
  });

  final String programId;
  final int day;
  final int estMinutes;
  final int budgetMinutes;
  final int weekday;
}

class CalRoutineStep {
  const CalRoutineStep({
    required this.programId,
    required this.day,
    required this.seq,
    required this.phase,
    required this.blockId,
    required this.drillId,
    required this.name,
    required this.dose,
    required this.minutes,
    required this.purpose,
  });

  final String programId;
  final int day;
  final int seq;
  final CalRoutinePhase phase;
  final String blockId;
  final String drillId;
  final String name;
  final String dose;
  final double minutes;
  final String purpose;
}

class CalWarmUpBlock {
  const CalWarmUpBlock({
    required this.id,
    required this.name,
    required this.phase,
    required this.order,
    required this.drillId,
    required this.exercise,
    required this.dose,
    required this.minutes,
    required this.purpose,
  });

  final String id;
  final String name;
  final CalRoutinePhase phase;
  final int order;
  final String drillId;
  final String exercise;
  final String dose;
  final double minutes;
  final String purpose;
}

class CalDrill {
  const CalDrill({required this.id, required this.name, required this.purpose});

  final String id;
  final String name;
  final String purpose;
}

class CalDose {
  const CalDose({
    required this.sets,
    required this.value,
    required this.isTimed,
  });

  final int sets;
  final int value;
  final bool isTimed;

  static final RegExp _setsBy = RegExp(
    r'(\d+)\s*[×x]\s*\(?(\d+(?:\.\d+)?)\s*(s\b|min)?',
  );
  static final RegExp _minutes = RegExp(r'(\d+(?:\.\d+)?)\s*min');
  static final RegExp _seconds = RegExp(r'(\d+)\s*s\b');
  static final RegExp _count = RegExp(r'(\d+)');

  static CalDose parse(String dose) {
    final setsBy = _setsBy.firstMatch(dose);
    if (setsBy != null) {
      final unit = setsBy.group(3);
      final raw = double.parse(setsBy.group(2)!);
      return CalDose(
        sets: int.parse(setsBy.group(1)!),
        value: unit == 'min'
            ? (raw * Duration.secondsPerMinute).round()
            : raw.round(),
        isTimed: unit != null,
      );
    }
    final minutes = _minutes.firstMatch(dose);
    if (minutes != null) {
      return CalDose(
        sets: 1,
        value: (double.parse(minutes.group(1)!) * Duration.secondsPerMinute)
            .round(),
        isTimed: true,
      );
    }
    final seconds = _seconds.firstMatch(dose);
    if (seconds != null) {
      return CalDose(
        sets: 1,
        value: int.parse(seconds.group(1)!),
        isTimed: true,
      );
    }
    final count = _count.firstMatch(dose);
    return CalDose(
      sets: 1,
      value: count == null ? 1 : int.parse(count.group(1)!),
      isTimed: false,
    );
  }
}
