import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/core/health/models/health_metric_reading.dart';
import 'package:floww/core/health/services/health_service.dart';
import 'package:floww/core/home/services/recovery_calculator.dart';

class _GatedHealth extends Health {
  int requests = 0;
  Completer<bool> gate = Completer<bool>();

  @override
  Future<void> configure() async {}

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) {
    requests++;
    return gate.future;
  }
}

HealthDayLog _day(
  DateTime date, {
  int steps = 0,
  int sleepMinutes = 0,
  int? restingHeartRate,
  double? hrvMs,
}) => HealthDayLog(
  date: date,
  steps: steps,
  activeCaloriesKcal: 0,
  sleepMinutes: sleepMinutes,
  workoutCount: 0,
  syncedAt: date,
  restingHeartRate: restingHeartRate,
  hrvMs: hrvMs,
);

void main() {
  final today = DateTime(2026, 12, 3);

  group('recovery needs sleep or HRV', () {
    const calculator = RecoveryCalculator();

    test('steps alone give no recovery instead of Low', () {
      final detail = calculator.build(
        history: [_day(today, steps: 1200)],
        date: today,
      );

      expect(detail.hasData, isFalse);
      expect(detail.levelLabel, isNot('Low'));
    });

    test('steps and resting heart rate alone give no recovery', () {
      final history = [
        for (var i = 1; i <= 5; i++)
          _day(today.subtract(Duration(days: i)), restingHeartRate: 60),
        _day(today, steps: 800, restingHeartRate: 58),
      ];

      expect(calculator.build(history: history, date: today).hasData, isFalse);
    });

    test('sleep turns recovery on and steps still count as energy', () {
      final detail = calculator.build(
        history: [_day(today, steps: 10000, sleepMinutes: 480)],
        date: today,
      );

      expect(detail.hasData, isTrue);
      expect(detail.percent, 100);
      expect(detail.levelLabel, 'High');
      expect(detail.metrics.map((metric) => metric.label), ['Sleep', 'Energy']);
    });

    test('HRV alone is enough for a recovery score', () {
      final detail = calculator.build(
        history: [_day(today, hrvMs: 50)],
        date: today,
      );

      expect(detail.hasData, isTrue);
      expect(detail.metrics.single.label, 'HRV');
    });
  });

  group('daily heart rate ranges', () {
    test('latest day gives value, range and the day before', () {
      final reading = HealthMetricReading.ofDays([
        HealthDayRange(
          value: 72,
          low: 55,
          high: 140,
          at: DateTime(2026, 12, 3, 9, 41),
        ),
        HealthDayRange(
          value: 68,
          low: 50,
          high: 120,
          at: DateTime(2026, 12, 1),
        ),
        HealthDayRange(
          value: 70,
          low: 52,
          high: 130,
          at: DateTime(2026, 12, 2),
        ),
      ])!;

      expect(reading.value, 72);
      expect(reading.at, DateTime(2026, 12, 3, 9, 41));
      expect(reading.previous, 70);
      expect(reading.low, 55);
      expect(reading.high, 140);
      expect(reading.hasRange, isTrue);
      expect(reading.history.map((sample) => sample.at), [
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 2),
        DateTime(2026, 12, 3),
      ]);
    });

    test('no days means no reading', () {
      expect(HealthMetricReading.ofDays(const []), isNull);
    });
  });

  group('permission requests', () {
    test('overlapping taps share one system prompt', () async {
      final health = _GatedHealth();
      final service = HealthService(client: health);

      final first = service.requestPermissions();
      final second = service.requestPermissions();
      final third = HealthService(client: health).requestPermissions();
      await Future<void>.delayed(Duration.zero);

      expect(health.requests, 1);

      health.gate.complete(true);
      expect(await Future.wait([first, second, third]), [true, true, true]);

      health.gate = Completer<bool>()..complete(true);
      expect(await service.requestPermissions(), isTrue);
      expect(health.requests, 2);
    });

    test('a failed prompt does not block the next request', () async {
      final health = _GatedHealth();
      final service = HealthService(client: health);

      final failed = service.requestPermissions();
      await Future<void>.delayed(Duration.zero);
      health.gate.completeError(StateError('denied'));
      await expectLater(failed, throwsA(isA<HealthServiceException>()));

      health.gate = Completer<bool>()..complete(true);
      expect(await service.requestPermissions(), isTrue);
      expect(health.requests, 2);
    });
  });
}
