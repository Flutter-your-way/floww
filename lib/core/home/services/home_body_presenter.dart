import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';
import 'package:floww/core/health/models/health_vitals.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';

class HomeBodyPresenter {
  HomeBodyPresenter._();

  static List<HomeBodyPinData> pinsOf(
    HealthVitals vitals, {
    required int caloriesEaten,
    required String recoveryLevel,
    required bool hasRecoveryData,
  }) => [
    if (vitals.sleep case final sleep? when sleep.value > 0)
      HomeBodyPinData(
        pin: HomeBodyPin.sleep,
        icon: AppIcons.sleep,
        value: HealthMetricKind.sleep.format(sleep.value),
        label: HealthMetricKind.sleep.label,
      ),
    if (vitals.hrv case final hrv? when hrv.value > 0)
      HomeBodyPinData(
        pin: HomeBodyPin.hrv,
        icon: AppIcons.hrv,
        value: HealthMetricKind.hrv.formatWithUnit(hrv.value),
        label: HealthMetricKind.hrv.label,
      ),
    if (caloriesEaten > 0)
      HomeBodyPinData(
        pin: HomeBodyPin.calories,
        icon: AppIcons.bolt,
        value: HealthMetricKind.steps.format(caloriesEaten.toDouble()),
        label: 'kcal eaten',
      ),
    if (vitals.steps case final steps? when steps.value > 0)
      HomeBodyPinData(
        pin: HomeBodyPin.steps,
        icon: AppIcons.steps,
        value: HealthMetricKind.steps.format(steps.value),
        label: HealthMetricKind.steps.label,
      ),
    if (hasRecoveryData)
      HomeBodyPinData(
        pin: HomeBodyPin.recovery,
        icon: AppIcons.recovery,
        value: recoveryLevel,
        label: 'Recovery',
      ),
  ];
}
