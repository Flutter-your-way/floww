import 'package:floww/config/utils/dates/app_date_utils.dart';

class NutritionAdapt {
  const NutritionAdapt({this.maintenanceKcal, this.boost = 1, this.holdUntil});

  static const NutritionAdapt none = NutritionAdapt();

  factory NutritionAdapt.fromJson(Object? json) {
    if (json is! Map) return none;
    final maintenance = json['maintenanceKcal'];
    final boost = json['boost'];
    final hold = json['holdUntil'];
    return NutritionAdapt(
      maintenanceKcal: maintenance is num && maintenance > 0
          ? maintenance.toDouble()
          : null,
      boost: boost is num && boost > 0 ? boost.toDouble() : 1,
      holdUntil: hold is String ? DateTime.tryParse(hold) : null,
    );
  }

  final double? maintenanceKcal;
  final double boost;
  final DateTime? holdUntil;

  bool holdsOn(DateTime day) {
    final until = holdUntil;
    if (until == null) return false;
    return !AppDateUtils.dateOnly(day).isAfter(AppDateUtils.dateOnly(until));
  }
}
