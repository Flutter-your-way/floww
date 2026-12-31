import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:floww/core/health/models/health_metric_reading.dart';

enum HealthKitMetric { vo2Max, heartRateRecovery, heartRate }

class HealthKitChannel {
  const HealthKitChannel();

  static const MethodChannel _channel = MethodChannel('floww/health_kit');
  static const String _authorizeMethod = 'requestAuthorization';
  static const String _samplesMethod = 'samples';
  static const String _dailyRangesMethod = 'dailyRanges';
  static const String _birthDateMethod = 'birthDate';

  Future<bool> requestAuthorization() async {
    if (!Platform.isIOS) return false;
    try {
      return await _channel.invokeMethod<bool>(_authorizeMethod) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e, stackTrace) {
      debugPrint('health kit authorization failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<DateTime?> birthDate() async {
    if (!Platform.isIOS) return null;
    try {
      final parts = await _channel.invokeMapMethod<String, int>(
        _birthDateMethod,
      );
      final year = parts?['year'];
      final month = parts?['month'];
      final day = parts?['day'];
      if (year == null || month == null || day == null) return null;
      return DateTime(year, month, day);
    } on MissingPluginException {
      return null;
    } on PlatformException catch (e, stackTrace) {
      debugPrint('health kit birth date failed: ${e.code}\n$stackTrace');
      return null;
    }
  }

  Future<List<HealthSample>> samples(
    HealthKitMetric metric,
    DateTime from,
    DateTime to,
  ) async {
    if (!Platform.isIOS) return const [];
    try {
      final raw = await _channel.invokeListMethod<Map>(_samplesMethod, {
        'type': metric.name,
        'from': from.millisecondsSinceEpoch,
        'to': to.millisecondsSinceEpoch,
      });
      return [
        for (final entry in raw ?? const <Map>[])
          if (entry['value'] is num && entry['date'] is num)
            HealthSample(
              value: (entry['value'] as num).toDouble(),
              at: DateTime.fromMillisecondsSinceEpoch(
                (entry['date'] as num).toInt(),
              ),
            ),
      ];
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e, stackTrace) {
      debugPrint('health kit samples failed: $e\n$stackTrace');
      return const [];
    }
  }

  Future<List<HealthDayRange>> dailyRanges(
    HealthKitMetric metric,
    DateTime from,
    DateTime to,
  ) async {
    if (!Platform.isIOS) return const [];
    try {
      final raw = await _channel.invokeListMethod<Map>(_dailyRangesMethod, {
        'type': metric.name,
        'from': from.millisecondsSinceEpoch,
        'to': to.millisecondsSinceEpoch,
      });
      return [
        for (final entry in raw ?? const <Map>[])
          if (entry['value'] is num && entry['date'] is num)
            HealthDayRange(
              value: (entry['value'] as num).toDouble(),
              low: (entry['low'] as num?)?.toDouble(),
              high: (entry['high'] as num?)?.toDouble(),
              at: DateTime.fromMillisecondsSinceEpoch(
                (entry['date'] as num).toInt(),
              ),
            ),
      ];
    } on MissingPluginException {
      return const [];
    } on PlatformException catch (e, stackTrace) {
      debugPrint('health kit daily ranges failed: $e\n$stackTrace');
      return const [];
    }
  }
}
