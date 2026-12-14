class SafetyStatus {
  const SafetyStatus({
    this.stopSignAt,
    this.stopSign,
    this.stopSignClearedAt,
    this.healthClearedAt,
  });

  static const SafetyStatus empty = SafetyStatus();

  static const String stopSignAtKey = 'stopSignAt';
  static const String stopSignKey = 'stopSign';
  static const String stopSignClearedAtKey = 'stopSignClearedAt';
  static const String healthClearedAtKey = 'healthClearedAt';

  final DateTime? stopSignAt;
  final String? stopSign;
  final DateTime? stopSignClearedAt;
  final DateTime? healthClearedAt;

  bool get hasOpenStopSign {
    final reported = stopSignAt;
    if (reported == null) return false;
    final cleared = stopSignClearedAt;
    return cleared == null || cleared.isBefore(reported);
  }

  bool get isHealthCleared => healthClearedAt != null;

  factory SafetyStatus.fromJson(Map<String, dynamic>? json) => SafetyStatus(
    stopSignAt: _date(json?[stopSignAtKey]),
    stopSign: json?[stopSignKey] as String?,
    stopSignClearedAt: _date(json?[stopSignClearedAtKey]),
    healthClearedAt: _date(json?[healthClearedAtKey]),
  );

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}
