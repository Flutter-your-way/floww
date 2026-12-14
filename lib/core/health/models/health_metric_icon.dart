import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';

extension HealthMetricIconX on HealthMetricKind {
  IconData get icon => switch (this) {
    HealthMetricKind.steps => AppIcons.steps,
    HealthMetricKind.sleep => AppIcons.sleep,
    HealthMetricKind.hrv => AppIcons.hrv,
    HealthMetricKind.heartRate => AppIcons.heartRate,
    HealthMetricKind.restingHeartRate => AppIcons.restingHr,
    HealthMetricKind.vo2Max => AppIcons.vo2Max,
    HealthMetricKind.heartRateRecovery => AppIcons.hrRecovery,
    HealthMetricKind.oxygenSaturation => AppIcons.bloodOxygen,
    HealthMetricKind.skinTemperature => AppIcons.skinTemp,
    HealthMetricKind.respiratoryRate => AppIcons.respRate,
    HealthMetricKind.weight => AppIcons.bodyComposition,
    HealthMetricKind.bodyFat => AppIcons.macros,
    HealthMetricKind.leanMass => AppIcons.workouts,
    HealthMetricKind.bodyMassIndex => AppIcons.bodyComposition,
  };
}
