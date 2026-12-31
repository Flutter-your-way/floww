class HealthResult {
  const HealthResult.granted({
    this.weightKg,
    this.heightCm,
    this.birthDate,
    this.stepsToday,
    this.lastSleep,
    this.restingBpm,
  }) : ok = true,
       message = null;

  const HealthResult.denied([this.message])
    : ok = false,
      weightKg = null,
      heightCm = null,
      birthDate = null,
      stepsToday = null,
      lastSleep = null,
      restingBpm = null;

  final bool ok;
  final String? message;
  final double? weightKg;
  final double? heightCm;
  final DateTime? birthDate;
  final int? stepsToday;
  final Duration? lastSleep;
  final int? restingBpm;

  Map<String, Object?> toJson() => {
    'ok': ok,
    'message': message,
    'weightKg': weightKg,
    'heightCm': heightCm,
    'born': birthDate == null ? null : _isoDay(birthDate!),
    'steps': stepsToday,
    'sleepMinutes': lastSleep?.inMinutes,
    'restingBpm': restingBpm,
  };

  static String _isoDay(DateTime day) {
    String pad(int value, int width) => value.toString().padLeft(width, '0');
    return '${pad(day.year, 4)}-${pad(day.month, 2)}-${pad(day.day, 2)}';
  }
}
