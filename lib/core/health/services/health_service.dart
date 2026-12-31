import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:floww/config/constants/app_integrations.dart';

import '../models/health_day_totals.dart';
import '../models/health_metric_reading.dart';
import '../models/health_prefill.dart';
import '../models/health_snapshot.dart';
import '../models/health_vitals.dart';
import 'package:floww/core/flow_score/services/trimp_calculator.dart';

import 'health_kit_channel.dart';

class HealthServiceException implements Exception {
  HealthServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HealthService {
  HealthService({Health? client, HealthKitChannel? healthKit})
    : _health = client ?? Health(),
      _healthKit = healthKit ?? const HealthKitChannel();

  static const int permissionsVersion = 5;
  static const String connectedKey = 'health_connected';
  static const Duration _vitalsWindow = Duration(days: 30);
  static const Duration _bodyWindow = Duration(days: 365);
  static const Duration _sleepLead = Duration(hours: 12);
  static const Duration _readTimeout = Duration(seconds: 8);
  static const Duration _authorizationTimeout = Duration(seconds: 90);

  final Health _health;
  final HealthKitChannel _healthKit;

  bool _configured = false;

  static Future<bool>? _authorizing;

  static bool get usesAppleHealth => Platform.isIOS;

  static String get sourceId => Platform.isIOS
      ? AppIntegrations.appleHealth
      : AppIntegrations.healthConnect;

  static String get sourceName => Platform.isIOS
      ? AppIntegrations.appleHealthName
      : AppIntegrations.healthConnectName;

  static HealthDataType get hrvType => Platform.isIOS
      ? HealthDataType.HEART_RATE_VARIABILITY_SDNN
      : HealthDataType.HEART_RATE_VARIABILITY_RMSSD;

  static HealthDataType get skinTemperatureType => Platform.isIOS
      ? HealthDataType.SLEEP_WRIST_TEMPERATURE
      : HealthDataType.SKIN_TEMPERATURE;

  static const List<HealthDataType> _sleepStageTypes = <HealthDataType>[
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.SLEEP_DEEP,
    HealthDataType.SLEEP_REM,
  ];

  static const List<HealthDataType> _sleepTypes = <HealthDataType>[
    HealthDataType.SLEEP_ASLEEP,
    ..._sleepStageTypes,
  ];

  static List<HealthDataType> get readTypes => <HealthDataType>[
    ..._coreTypes,
    ..._sleepStageTypes,
    ..._vitalTypes,
    ..._bodyTypes,
  ];

  static List<HealthDataType> get _vitalTypes => <HealthDataType>[
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.RESPIRATORY_RATE,
    skinTemperatureType,
  ];

  static List<HealthDataType> get _bodyTypes => <HealthDataType>[
    HealthDataType.WEIGHT,
    HealthDataType.HEIGHT,
    HealthDataType.BODY_FAT_PERCENTAGE,
    HealthDataType.LEAN_BODY_MASS,
    if (Platform.isIOS) HealthDataType.BODY_MASS_INDEX,
  ];

  static List<HealthDataType> get _coreTypes => <HealthDataType>[
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.HEART_RATE,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.WORKOUT,
    hrvType,
  ];

  static List<HealthDataType> get _dailyTypes => <HealthDataType>[
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.WORKOUT,
  ];

  List<HealthDataAccess> _readAccessOf(List<HealthDataType> types) =>
      List<HealthDataAccess>.filled(types.length, HealthDataAccess.READ);

  Future<void> configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  Future<bool> isSupported() async {
    if (Platform.isIOS) return true;
    if (!Platform.isAndroid) return false;
    try {
      return await _health.isHealthConnectAvailable();
    } catch (e, stackTrace) {
      debugPrint('isSupported failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<bool> needsHealthConnectInstall() async {
    if (!Platform.isAndroid) return false;
    try {
      final status = await _health.getHealthConnectSdkStatus();
      return status ==
          HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired;
    } catch (e, stackTrace) {
      debugPrint('needsHealthConnectInstall failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<void> installHealthConnect() async {
    try {
      await _health.installHealthConnect();
    } catch (e, stackTrace) {
      debugPrint('installHealthConnect failed: $e\n$stackTrace');
    }
  }

  Future<bool> hasPermissions() async {
    if (Platform.isIOS) return _isConnected();
    await configure();
    try {
      final granted = await _health.hasPermissions(
        _coreTypes,
        permissions: _readAccessOf(_coreTypes),
      );
      return granted ?? false;
    } catch (e, stackTrace) {
      debugPrint('hasPermissions failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<bool?> grantedStatus() async {
    if (!Platform.isAndroid) return null;
    if (!await isSupported()) return false;
    await configure();
    try {
      final grants = await Future.wait([
        for (final type in _coreTypes)
          _health
              .hasPermissions([type], permissions: _readAccessOf([type]))
              .timeout(_readTimeout, onTimeout: () => false),
      ]);
      return grants.any((granted) => granted ?? false);
    } catch (e, stackTrace) {
      debugPrint('grantedStatus failed: $e\n$stackTrace');
      return null;
    }
  }

  Future<bool> _isConnected() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(connectedKey) ?? false;
    } catch (e, stackTrace) {
      debugPrint('read health connection flag failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<bool> requestPermissions() async {
    final pending = _authorizing;
    if (pending != null) return pending;
    final request = _authorize();
    _authorizing = request;
    try {
      return await request;
    } finally {
      if (identical(_authorizing, request)) _authorizing = null;
    }
  }

  Future<bool> _authorize() async {
    await configure();
    try {
      final granted =
          await (Platform.isIOS
                  ? _healthKit.requestAuthorization()
                  : _health.requestAuthorization(
                      readTypes,
                      permissions: _readAccessOf(readTypes),
                    ))
              .timeout(_authorizationTimeout);
      if (granted) await _requestBackgroundAccess();
      return granted;
    } on TimeoutException catch (e, stackTrace) {
      debugPrint('requestPermissions timed out: $e\n$stackTrace');
      throw HealthServiceException(
        '$sourceName did not respond. Please try again.',
      );
    } catch (e, stackTrace) {
      debugPrint('requestPermissions failed: $e\n$stackTrace');
      throw HealthServiceException(
        'Could not open $sourceName. Please try again.',
      );
    }
  }

  Future<void> _requestBackgroundAccess() async {
    if (!Platform.isAndroid) return;
    try {
      if (!await _health.isHealthDataInBackgroundAvailable()) return;
      if (await _health.isHealthDataInBackgroundAuthorized()) return;
      await _health.requestHealthDataInBackgroundAuthorization().timeout(
        _authorizationTimeout,
      );
    } catch (e, stackTrace) {
      debugPrint('background health access failed: $e\n$stackTrace');
    }
  }

  static const String peakHeartRateKey = 'health_peak_hr';
  static const String peakHeartRateDateKey = 'health_peak_hr_date';
  static const int peakHeartRateDays = 90;

  Future<double> _observedPeak(List<HeartRateSample> samples) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final storedAt = DateTime.tryParse(
      prefs.getString(peakHeartRateDateKey) ?? '',
    );
    var peak =
        storedAt != null && now.difference(storedAt).inDays <= peakHeartRateDays
        ? prefs.getDouble(peakHeartRateKey) ?? 0
        : 0.0;
    final today = samples.fold<double>(
      0,
      (max, sample) => sample.bpm > max ? sample.bpm : max,
    );
    if (today > peak) {
      peak = today;
      await prefs.setDouble(peakHeartRateKey, peak);
      await prefs.setString(peakHeartRateDateKey, now.toIso8601String());
    }
    return peak;
  }

  Future<double?> _workoutTrimpOf(
    List<HealthDataPoint> workouts,
    DateTime from,
    DateTime to,
    int? age,
  ) async {
    if (workouts.isEmpty) return null;
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.HEART_RATE],
      startTime: from,
      endTime: to,
    );
    final samples = [
      for (final point in points)
        if (point.value is NumericHealthValue)
          HeartRateSample(
            at: point.dateFrom,
            bpm: (point.value as NumericHealthValue).numericValue.toDouble(),
          ),
    ];
    if (samples.isEmpty) return null;
    final maxHeartRate = TrimpCalculator.maxHeartRateOf(
      age: age,
      observedPeak: await _observedPeak(samples),
    );
    var total = 0.0;
    for (final workout in workouts) {
      total += TrimpCalculator.trimpOf(
        samples,
        start: workout.dateFrom,
        end: workout.dateTo,
        maxHeartRate: maxHeartRate,
      );
    }
    return total > 0 ? total : null;
  }

  Future<HealthSnapshot> fetchTodaySnapshot({int? age}) async {
    await configure();
    try {
      final now = DateTime.now();
      final dayStart = DateTime(now.year, now.month, now.day);
      final sleepWindowStart = dayStart.subtract(_sleepLead);

      final steps = await _health.getTotalStepsInInterval(dayStart, now) ?? 0;

      final dailyPoints = await _health.getHealthDataFromTypes(
        types: _dailyTypes,
        startTime: dayStart,
        endTime: now,
      );

      final sleepPoints = await _health.getHealthDataFromTypes(
        types: _sleepTypes,
        startTime: sleepWindowStart,
        endTime: now,
      );

      final hrvPoints = await _health.getHealthDataFromTypes(
        types: [hrvType],
        startTime: sleepWindowStart,
        endTime: now,
      );

      var activeCalories = 0.0;
      var workoutCount = 0;
      var workoutMinutes = 0;
      int? restingHeartRate;
      final workouts = <HealthDataPoint>[];

      for (final point in dailyPoints) {
        final value = point.value;
        if (point.type == HealthDataType.WORKOUT) {
          workouts.add(point);
          workoutCount++;
          workoutMinutes += point.dateTo.difference(point.dateFrom).inMinutes;
        } else if (value is NumericHealthValue) {
          if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED) {
            activeCalories += value.numericValue;
          } else if (point.type == HealthDataType.RESTING_HEART_RATE) {
            restingHeartRate = value.numericValue.round();
          }
        }
      }

      var hrvTotal = 0.0;
      var hrvCount = 0;
      for (final point in hrvPoints) {
        final value = point.value;
        if (value is NumericHealthValue) {
          hrvTotal += value.numericValue;
          hrvCount++;
        }
      }

      return HealthSnapshot(
        steps: steps,
        activeCaloriesKcal: activeCalories.round(),
        restingHeartRate: restingHeartRate,
        sleepMinutes: _sleepMinutesOf(sleepPoints).round(),
        workoutCount: workoutCount,
        workoutMinutes: workoutMinutes,
        workoutTrimp: await _workoutTrimpOf(
          workouts,
          dayStart,
          now,
          age,
        ).catchError((_) => null),
        syncedAt: now,
        hrvMs: hrvCount == 0 ? null : hrvTotal / hrvCount,
      );
    } catch (e, stackTrace) {
      debugPrint('fetchTodaySnapshot failed: $e\n$stackTrace');
      throw HealthServiceException('Could not read your $sourceName data.');
    }
  }

  Future<List<HealthDayTotals>> fetchPastDays(int days) async {
    await configure();
    final now = DateTime.now();
    final dates = [
      for (var offset = days; offset > 0; offset--)
        DateTime(now.year, now.month, now.day - offset),
    ];
    if (dates.isEmpty) return const [];
    try {
      final steps = await Future.wait([
        for (final day in dates)
          _health
              .getTotalStepsInInterval(
                day,
                DateTime(day.year, day.month, day.day + 1),
              )
              .timeout(_readTimeout, onTimeout: () => null),
      ]);
      final sleep = await _pastSleepOf(dates);
      return [
        for (var index = 0; index < dates.length; index++)
          HealthDayTotals(
            date: dates[index],
            steps: steps[index] ?? 0,
            sleepMinutes: sleep[dates[index]] ?? 0,
          ),
      ];
    } catch (e, stackTrace) {
      debugPrint('fetchPastDays failed: $e\n$stackTrace');
      return const [];
    }
  }

  Future<Map<DateTime, int>> _pastSleepOf(List<DateTime> dates) async {
    try {
      final points = await _health
          .getHealthDataFromTypes(
            types: _sleepTypes,
            startTime: dates.first.subtract(_sleepLead),
            endTime: DateTime(
              dates.last.year,
              dates.last.month,
              dates.last.day,
              _noonMinutes ~/ Duration.minutesPerHour,
            ),
          )
          .timeout(_readTimeout);
      final nights = <DateTime, List<HealthDataPoint>>{};
      for (final point in points) {
        final shifted = point.dateTo.add(_sleepLead);
        nights
            .putIfAbsent(
              DateTime(shifted.year, shifted.month, shifted.day),
              () => [],
            )
            .add(point);
      }
      return {
        for (final night in nights.entries)
          night.key: _sleepMinutesOf(night.value).round(),
      };
    } catch (e, stackTrace) {
      debugPrint('past sleep failed: $e\n$stackTrace');
      return const {};
    }
  }

  static const int prefillDays = 14;
  static const int prefillWorkoutDays = 28;
  static const int _minutesPerDay = Duration.minutesPerDay;
  static const int _noonMinutes = 12 * Duration.minutesPerHour;

  Future<HealthPrefill> fetchPrefill() async {
    await configure();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final from = today.subtract(const Duration(days: prefillDays));
    final results = await Future.wait<Object?>([
      _readingOf(HealthDataType.WEIGHT, now.subtract(_bodyWindow), now),
      _readingOf(HealthDataType.HEIGHT, now.subtract(_bodyWindow), now),
      _dailyStepsOf(from, today),
      _sleepTimesOf(from, now),
      _workoutDaysOf(
        today.subtract(const Duration(days: prefillWorkoutDays)),
        now,
      ),
      _healthKit.birthDate().timeout(_readTimeout, onTimeout: () => null),
    ]);
    final weight = results[0] as HealthMetricReading?;
    final height = results[1] as HealthMetricReading?;
    final steps = results[2] as List<double>;
    final sleep = results[3] as ({int? bed, int? wake, int nights});
    final heightValue = height?.value;
    return HealthPrefill(
      weightKg: weight?.value,
      heightCm: heightValue == null
          ? null
          : heightValue < 3
          ? heightValue * 100
          : heightValue,
      averageSteps: steps.isEmpty
          ? null
          : steps.reduce((a, b) => a + b) / steps.length,
      stepDays: steps.length,
      bedtimeMinutes: sleep.bed,
      wakeMinutes: sleep.wake,
      sleepNights: sleep.nights,
      workoutDays: results[4] as int?,
      birthDate: results[5] as DateTime?,
    );
  }

  Future<List<double>> _dailyStepsOf(DateTime from, DateTime today) async {
    try {
      final totals = await Future.wait([
        for (
          var day = from;
          day.isBefore(today);
          day = DateTime(day.year, day.month, day.day + 1)
        )
          _health
              .getTotalStepsInInterval(
                day,
                DateTime(day.year, day.month, day.day + 1),
              )
              .timeout(_readTimeout, onTimeout: () => null),
      ]);
      return [
        for (final total in totals)
          if ((total ?? 0) > 0) total!.toDouble(),
      ];
    } catch (e, stackTrace) {
      debugPrint('prefill steps failed: $e\n$stackTrace');
      return const [];
    }
  }

  Future<({int? bed, int? wake, int nights})> _sleepTimesOf(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final points = await _health
          .getHealthDataFromTypes(
            types: _sleepTypes,
            startTime: from,
            endTime: to,
          )
          .timeout(_readTimeout);
      final starts = <DateTime, DateTime>{};
      final ends = <DateTime, DateTime>{};
      for (final point in points) {
        final night = DateTime(
          point.dateTo.year,
          point.dateTo.month,
          point.dateTo.day,
        );
        final start = starts[night];
        if (start == null || point.dateFrom.isBefore(start)) {
          starts[night] = point.dateFrom;
        }
        final end = ends[night];
        if (end == null || point.dateTo.isAfter(end)) {
          ends[night] = point.dateTo;
        }
      }
      if (starts.isEmpty) return (bed: null, wake: null, nights: 0);
      int clockOf(DateTime time) => time.hour * 60 + time.minute;
      int bedOffset(DateTime time) {
        final minutes = clockOf(time);
        return minutes < _noonMinutes ? minutes + _minutesPerDay : minutes;
      }

      final beds = [for (final time in starts.values) bedOffset(time)];
      final wakes = [for (final time in ends.values) clockOf(time)];
      final bed =
          (beds.reduce((a, b) => a + b) / beds.length).round() % _minutesPerDay;
      final wake = (wakes.reduce((a, b) => a + b) / wakes.length).round();
      return (bed: bed, wake: wake, nights: starts.length);
    } catch (e, stackTrace) {
      debugPrint('prefill sleep failed: $e\n$stackTrace');
      return (bed: null, wake: null, nights: 0);
    }
  }

  Future<int?> _workoutDaysOf(DateTime from, DateTime to) async {
    try {
      final points = await _health
          .getHealthDataFromTypes(
            types: const [HealthDataType.WORKOUT],
            startTime: from,
            endTime: to,
          )
          .timeout(_readTimeout);
      return {
        for (final point in points)
          DateTime(
            point.dateFrom.year,
            point.dateFrom.month,
            point.dateFrom.day,
          ),
      }.length;
    } catch (e, stackTrace) {
      debugPrint('prefill workouts failed: $e\n$stackTrace');
      return null;
    }
  }

  Future<HealthVitals> fetchVitals() async {
    await configure();
    final now = DateTime.now();
    final vitalsStart = now.subtract(_vitalsWindow);
    final bodyStart = now.subtract(_bodyWindow);

    final results = await Future.wait([
      _stepsReading(vitalsStart, now),
      _sleepReading(vitalsStart, now),
      _readingOf(hrvType, vitalsStart, now),
      _readingOf(HealthDataType.RESTING_HEART_RATE, vitalsStart, now),
      _kitReadingOf(HealthKitMetric.vo2Max, bodyStart, now),
      _kitReadingOf(HealthKitMetric.heartRateRecovery, vitalsStart, now),
      _readingOf(
        HealthDataType.BLOOD_OXYGEN,
        vitalsStart,
        now,
        transform: _asPercent,
      ),
      _readingOf(skinTemperatureType, vitalsStart, now),
      _readingOf(HealthDataType.RESPIRATORY_RATE, vitalsStart, now),
      _readingOf(HealthDataType.WEIGHT, bodyStart, now),
      _readingOf(
        HealthDataType.BODY_FAT_PERCENTAGE,
        bodyStart,
        now,
        transform: _asPercent,
      ),
      _readingOf(HealthDataType.LEAN_BODY_MASS, bodyStart, now),
      if (Platform.isIOS)
        _readingOf(HealthDataType.BODY_MASS_INDEX, bodyStart, now)
      else
        Future<HealthMetricReading?>.value(),
      if (Platform.isIOS)
        _kitDailyReadingOf(HealthKitMetric.heartRate, vitalsStart, now)
      else
        _readingOf(HealthDataType.HEART_RATE, vitalsStart, now),
    ]);

    return HealthVitals(
      steps: results[0],
      sleep: results[1],
      hrv: results[2],
      restingHeartRate: results[3],
      vo2Max: results[4],
      heartRateRecovery: results[5],
      oxygenSaturation: results[6],
      skinTemperature: results[7],
      respiratoryRate: results[8],
      weight: results[9],
      bodyFat: results[10],
      leanMass: results[11],
      bodyMassIndex: results[12],
      heartRate: results[13],
    );
  }

  static double _sleepMinutesOf(List<HealthDataPoint> points) {
    var staged = 0.0;
    var unspecified = 0.0;
    for (final point in points) {
      final value = point.value;
      if (value is! NumericHealthValue) continue;
      if (_sleepStageTypes.contains(point.type)) {
        staged += value.numericValue;
      } else if (point.type == HealthDataType.SLEEP_ASLEEP) {
        unspecified += value.numericValue;
      }
    }
    return staged > 0 ? staged : unspecified;
  }

  Future<HealthMetricReading?> _stepsReading(DateTime from, DateTime to) async {
    try {
      final today = DateTime(to.year, to.month, to.day);
      final days = [
        for (
          var day = DateTime(from.year, from.month, from.day);
          !day.isAfter(today);
          day = DateTime(day.year, day.month, day.day + 1)
        )
          day,
      ];
      final totals = await Future.wait([
        for (final day in days)
          _health
              .getTotalStepsInInterval(
                day,
                day == today ? to : DateTime(day.year, day.month, day.day + 1),
              )
              .timeout(_readTimeout, onTimeout: () => null),
      ]);
      final samples = <HealthSample>[
        for (var i = 0; i < days.length; i++)
          if ((totals[i] ?? 0) > 0 || days[i] == today)
            HealthSample(
              value: (totals[i] ?? 0).toDouble(),
              at: days[i] == today ? to : days[i],
            ),
      ];
      if (samples.every((sample) => sample.value == 0)) return null;
      return HealthMetricReading.latestOf(samples);
    } catch (e, stackTrace) {
      debugPrint('read steps failed: $e\n$stackTrace');
      return null;
    }
  }

  Future<HealthMetricReading?> _sleepReading(DateTime from, DateTime to) async {
    try {
      final points = await _health
          .getHealthDataFromTypes(
            types: _sleepTypes,
            startTime: from,
            endTime: to,
          )
          .timeout(_readTimeout);
      debugPrint('health read sleep: ${points.length} points');
      final nights = <DateTime, List<HealthDataPoint>>{};
      final wokeAt = <DateTime, DateTime>{};
      for (final point in points) {
        final night = DateTime(
          point.dateTo.year,
          point.dateTo.month,
          point.dateTo.day,
        );
        nights.putIfAbsent(night, () => []).add(point);
        final seen = wokeAt[night];
        if (seen == null || point.dateTo.isAfter(seen)) {
          wokeAt[night] = point.dateTo;
        }
      }
      final samples = <HealthSample>[
        for (final entry in nights.entries)
          if (_sleepMinutesOf(entry.value) > 0)
            HealthSample(
              value: _sleepMinutesOf(entry.value) / 60,
              at: wokeAt[entry.key]!,
            ),
      ];
      return HealthMetricReading.latestOf(samples);
    } catch (e, stackTrace) {
      debugPrint('read sleep failed: $e\n$stackTrace');
      return null;
    }
  }

  static double _asPercent(double value) => value <= 1 ? value * 100 : value;

  Future<HealthMetricReading?> _readingOf(
    HealthDataType type,
    DateTime from,
    DateTime to, {
    double Function(double value)? transform,
  }) async {
    try {
      final points = await _health
          .getHealthDataFromTypes(types: [type], startTime: from, endTime: to)
          .timeout(_readTimeout);
      debugPrint('health read ${type.name}: ${points.length} points');
      final samples = <HealthSample>[];
      for (final point in points) {
        final value = point.value;
        if (value is! NumericHealthValue) continue;
        final number = value.numericValue.toDouble();
        samples.add(
          HealthSample(
            value: transform == null ? number : transform(number),
            at: point.dateTo,
          ),
        );
      }
      return HealthMetricReading.latestOf(samples);
    } catch (e, stackTrace) {
      debugPrint('read ${type.name} failed: $e\n$stackTrace');
      return null;
    }
  }

  Future<HealthMetricReading?> _kitReadingOf(
    HealthKitMetric metric,
    DateTime from,
    DateTime to,
  ) async => HealthMetricReading.latestOf(
    await _healthKit
        .samples(metric, from, to)
        .timeout(_readTimeout, onTimeout: () => const []),
  );

  Future<HealthMetricReading?> _kitDailyReadingOf(
    HealthKitMetric metric,
    DateTime from,
    DateTime to,
  ) async => HealthMetricReading.ofDays(
    await _healthKit
        .dailyRanges(metric, from, to)
        .timeout(_readTimeout, onTimeout: () => const []),
  );

  static bool get canOpenSourceApp => Platform.isIOS;

  Future<bool> openSourceApp() async {
    if (!canOpenSourceApp) return false;
    try {
      return await launchUrl(
        Uri.parse(AppIntegrations.appleHealthAppUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (e, stackTrace) {
      debugPrint('openSourceApp failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<List<int>> fetchHeartRateSamples(DateTime from, DateTime to) async {
    if (!to.isAfter(from)) return const [];
    try {
      await configure();
      if (!await hasPermissions()) return const [];
      final points = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.HEART_RATE],
        startTime: from,
        endTime: to,
      );
      final samples = <int>[];
      for (final point in points) {
        final value = point.value;
        if (value is NumericHealthValue) {
          samples.add(value.numericValue.round());
        }
      }
      return samples;
    } catch (e, stackTrace) {
      debugPrint('fetchHeartRateSamples failed: $e\n$stackTrace');
      return const [];
    }
  }
}
