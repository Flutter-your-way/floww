import 'package:floww/core/calisthenics/models/cal_level.dart';

class CalGate {
  const CalGate({
    required this.id,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.max,
    required this.gates,
  });

  final String id;
  final String name;
  final String shortName;
  final String unit;
  final double max;
  final Map<CalLevel, double> gates;

  bool hasGate(CalLevel level) => gates.containsKey(level);

  bool passes(CalLevel level, double? result) {
    final gate = gates[level];
    return gate != null && result != null && result >= gate;
  }

  CalLevel get firstLevel {
    for (final level in CalLevel.values) {
      if (gates.containsKey(level)) return level;
    }
    return CalLevel.ad;
  }
}

class CalGateCoverage {
  const CalGateCoverage({
    required this.gate,
    required this.level,
    required this.value,
    required this.programId,
    required this.exerciseIds,
  });

  final String gate;
  final CalLevel level;
  final double value;
  final String programId;
  final List<String> exerciseIds;
}
