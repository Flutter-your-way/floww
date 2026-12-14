import 'dart:math' as math;

class HeartRateSample {
  const HeartRateSample({required this.at, required this.bpm});

  final DateTime at;
  final double bpm;
}

class TrimpCalculator {
  const TrimpCalculator._();

  static const double ageIntercept = 208;
  static const double ageSlope = 0.7;
  static const int defaultAge = 35;
  static const double maxSampleGapMinutes = 5;
  static const List<double> zoneFloors = [0.5, 0.6, 0.7, 0.8, 0.9];

  static double maxHeartRateOf({int? age, double observedPeak = 0}) {
    final predicted = ageIntercept - ageSlope * (age ?? defaultAge);
    return math.max(predicted, observedPeak);
  }

  static int zoneWeightOf(double bpm, double maxHeartRate) {
    if (maxHeartRate <= 0) return 0;
    final share = bpm / maxHeartRate;
    var weight = 0;
    for (var index = 0; index < zoneFloors.length; index++) {
      if (share >= zoneFloors[index]) weight = index + 1;
    }
    return weight;
  }

  static double trimpOf(
    List<HeartRateSample> samples, {
    required DateTime start,
    required DateTime end,
    required double maxHeartRate,
  }) {
    final inside = [
      for (final sample in samples)
        if (!sample.at.isBefore(start) && sample.at.isBefore(end)) sample,
    ]..sort((a, b) => a.at.compareTo(b.at));
    var total = 0.0;
    for (var index = 0; index < inside.length; index++) {
      final next = index + 1 < inside.length ? inside[index + 1].at : end;
      final minutes = math.min(
        next.difference(inside[index].at).inSeconds / Duration.secondsPerMinute,
        maxSampleGapMinutes,
      );
      total += minutes * zoneWeightOf(inside[index].bpm, maxHeartRate);
    }
    return (total * 10).round() / 10;
  }
}
