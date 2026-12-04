import 'package:floww/config/utils/dates/app_date_utils.dart';

enum HealthTrend { up, down, flat }

class HealthSample {
  const HealthSample({required this.value, required this.at});

  final double value;
  final DateTime at;
}

class HealthDayRange {
  const HealthDayRange({
    required this.value,
    required this.at,
    this.low,
    this.high,
  });

  final double value;
  final DateTime at;
  final double? low;
  final double? high;
}

class HealthMetricReading {
  const HealthMetricReading({
    required this.value,
    required this.at,
    this.previous,
    this.low,
    this.high,
    this.history = const [],
  });

  static const double _flatThreshold = 0.005;

  final double value;
  final DateTime at;
  final double? previous;
  final double? low;
  final double? high;
  final List<HealthSample> history;

  bool get hasRange {
    final low = this.low;
    final high = this.high;
    return low != null && high != null && high > low;
  }

  HealthTrend get trend {
    final previous = this.previous;
    if (previous == null || previous == 0) return HealthTrend.flat;
    final change = (value - previous) / previous.abs();
    if (change.abs() < _flatThreshold) return HealthTrend.flat;
    return change > 0 ? HealthTrend.up : HealthTrend.down;
  }

  List<HealthSample> historySince(DateTime from) => [
    for (final sample in history)
      if (!sample.at.isBefore(from)) sample,
  ];

  static HealthMetricReading? ofDays(List<HealthDayRange> days) {
    if (days.isEmpty) return null;
    final sorted = [...days]..sort((a, b) => a.at.compareTo(b.at));
    final latest = sorted.last;
    final previous = sorted.length > 1 ? sorted[sorted.length - 2] : null;
    return HealthMetricReading(
      value: latest.value,
      at: latest.at,
      previous: previous?.value,
      low: latest.low,
      high: latest.high,
      history: [
        for (final day in sorted)
          HealthSample(value: day.value, at: AppDateUtils.dateOnly(day.at)),
      ],
    );
  }

  static HealthMetricReading? latestOf(List<HealthSample> samples) {
    if (samples.isEmpty) return null;
    final totals = <DateTime, double>{};
    final counts = <DateTime, int>{};
    final lastAt = <DateTime, DateTime>{};
    final lows = <DateTime, double>{};
    final highs = <DateTime, double>{};
    for (final sample in samples) {
      final day = AppDateUtils.dateOnly(sample.at);
      final low = lows[day];
      final high = highs[day];
      if (low == null || sample.value < low) lows[day] = sample.value;
      if (high == null || sample.value > high) highs[day] = sample.value;
      totals[day] = (totals[day] ?? 0) + sample.value;
      counts[day] = (counts[day] ?? 0) + 1;
      final seen = lastAt[day];
      if (seen == null || sample.at.isAfter(seen)) lastAt[day] = sample.at;
    }
    final days = totals.keys.toList()..sort();
    final latest = days.last;
    final previous = days.length > 1 ? days[days.length - 2] : null;
    return HealthMetricReading(
      value: totals[latest]! / counts[latest]!,
      at: lastAt[latest]!,
      previous: previous == null ? null : totals[previous]! / counts[previous]!,
      low: lows[latest],
      high: highs[latest],
      history: [
        for (final day in days)
          HealthSample(value: totals[day]! / counts[day]!, at: day),
      ],
    );
  }
}
