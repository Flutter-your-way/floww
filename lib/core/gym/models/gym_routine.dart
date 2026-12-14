class GymDrill {
  const GymDrill({
    required this.id,
    required this.blockId,
    required this.block,
    required this.name,
    required this.dose,
    required this.minutes,
    required this.purpose,
  });

  static const String generalRaise = 'G1';
  static const String jointPrep = 'G2';
  static const String rampUp = 'R-STR';
  static const String breathingWalk = 'C-BREATH';

  final String id;
  final String blockId;
  final String block;
  final String name;
  final String dose;
  final double minutes;
  final String purpose;

  bool get isRampUp => blockId == rampUp;
}

class GymRoutineStep {
  const GymRoutineStep({
    required this.programId,
    required this.day,
    required this.seq,
    required this.isWarmUp,
    required this.drillId,
  });

  final String programId;
  final int day;
  final int seq;
  final bool isWarmUp;
  final String drillId;
}
