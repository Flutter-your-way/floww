class HealthPrefill {
  const HealthPrefill({
    this.weightKg,
    this.heightCm,
    this.birthDate,
    this.averageSteps,
    this.stepDays = 0,
    this.bedtimeMinutes,
    this.wakeMinutes,
    this.sleepNights = 0,
    this.workoutDays,
  });

  static const HealthPrefill empty = HealthPrefill();

  final double? weightKg;
  final double? heightCm;
  final DateTime? birthDate;
  final double? averageSteps;
  final int stepDays;
  final int? bedtimeMinutes;
  final int? wakeMinutes;
  final int sleepNights;
  final int? workoutDays;

  bool get hasData =>
      weightKg != null ||
      heightCm != null ||
      averageSteps != null ||
      bedtimeMinutes != null ||
      workoutDays != null;
}
