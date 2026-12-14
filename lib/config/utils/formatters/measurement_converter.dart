class MeasurementConverter {
  MeasurementConverter._();

  static const double _centimetersPerInch = 2.54;
  static const double _poundsPerKilogram = 2.2046226218;
  static const int _inchesPerFoot = 12;
  static final RegExp _feetInches = RegExp(
    r'''^\s*(\d)\s*(?:'|’|′|ft|feet|foot|\.)?\s*(\d{1,2})?\s*(?:"|”|″|in|inch|inches)?\s*$''',
    caseSensitive: false,
  );

  static double cmToInches(double centimeters) =>
      centimeters / _centimetersPerInch;

  static double inchesToCm(double inches) => inches * _centimetersPerInch;

  static double kgToLbs(double kilograms) => kilograms * _poundsPerKilogram;

  static double lbsToKg(double pounds) => pounds / _poundsPerKilogram;

  static String trimmed(double value) {
    final rounded = (value * 10).round() / 10;
    return rounded % 1 == 0
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(1);
  }

  static String feetInchesLabel(double centimeters) {
    final total = cmToInches(centimeters).round();
    return "${total ~/ _inchesPerFoot}'${total % _inchesPerFoot}\"";
  }

  static double? feetInchesToCm(String text) {
    final match = _feetInches.firstMatch(text);
    if (match == null) return null;
    final feet = int.parse(match.group(1)!);
    final inches = int.tryParse(match.group(2) ?? '') ?? 0;
    if (inches >= _inchesPerFoot) return null;
    return inchesToCm((feet * _inchesPerFoot + inches).toDouble());
  }
}
