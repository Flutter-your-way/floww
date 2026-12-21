class NumberFormatter {
  NumberFormatter._();

  static String grouped(int value) {
    final digits = value.abs().toString();
    final buffer = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String compact(double value, {int groupedBelow = 10000}) {
    final rounded = value.round();
    if (rounded.abs() < groupedBelow) return grouped(rounded);
    const suffixes = ['k', 'M', 'B', 'T'];
    var scaled = value / 1000;
    var index = 0;
    while (index < suffixes.length - 1 &&
        double.parse(scaled.abs().toStringAsFixed(1)) >= 1000) {
      scaled /= 1000;
      index++;
    }
    return '${trimmed(double.parse(scaled.toStringAsFixed(1)))}'
        '${suffixes[index]}';
  }

  static String clock(int seconds) {
    final minutes = seconds ~/ Duration.secondsPerMinute;
    final remainder = seconds % Duration.secondsPerMinute;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainder.toString().padLeft(2, '0')}';
  }

  static String duration(int seconds) {
    final minutes = seconds ~/ Duration.secondsPerMinute;
    final remainder = seconds % Duration.secondsPerMinute;
    if (minutes == 0) return '${remainder}s';
    if (remainder == 0) return '${minutes}m';
    return '${minutes}m ${remainder}s';
  }

  static String trimmed(double value, {int digits = 1}) {
    if (value == value.roundToDouble()) return value.round().toString();
    return value.toStringAsFixed(digits);
  }
}
