import 'package:floww/config/utils/dates/app_date_utils.dart';

enum FlowIllness { none, aboveNeck, belowNeck }

enum FlowOutsideActivity { none, some, fullSession }

class FlowCheckIn {
  const FlowCheckIn({
    required this.answeredAt,
    this.sleepHours,
    this.sleepQuality,
    this.energy,
    this.soreness,
    this.stress,
    this.illness = FlowIllness.none,
    this.outsideActivity,
  });

  factory FlowCheckIn.fromJson(Map<String, dynamic> json) => FlowCheckIn(
    answeredAt:
        DateTime.tryParse(json['answeredAt'] as String? ?? '')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    sleepHours: _itemOf(json['sleepHours']),
    sleepQuality: _itemOf(json['sleepQuality']),
    energy: _itemOf(json['energy']),
    soreness: _itemOf(json['soreness']),
    stress: _itemOf(json['stress']),
    illness:
        FlowIllness.values.asNameMap()[json['illness']] ?? FlowIllness.none,
    outsideActivity: FlowOutsideActivity.values
        .asNameMap()[json['outsideActivity']],
  );

  static const int minItem = 1;
  static const int maxItem = 5;
  static const int lowItem = 2;

  final DateTime answeredAt;
  final int? sleepHours;
  final int? sleepQuality;
  final int? energy;
  final int? soreness;
  final int? stress;
  final FlowIllness illness;
  final FlowOutsideActivity? outsideActivity;

  List<int?> get items => [sleepHours, sleepQuality, energy, soreness, stress];

  List<int> get answered => [for (final item in items) ?item];

  bool get isFull => answered.length == items.length;

  bool get hasAnswers => answered.isNotEmpty;

  bool get hasLowestAnswer => answered.contains(minItem);

  static int sleepHoursItemOf(double hours) {
    if (hours < 5) return 1;
    if (hours < 6) return 2;
    if (hours < 7) return 3;
    if (hours < 8) return 4;
    return 5;
  }

  FlowCheckIn copyWith({
    int? sleepHours,
    int? sleepQuality,
    int? energy,
    int? soreness,
    int? stress,
    FlowIllness? illness,
    FlowOutsideActivity? outsideActivity,
    DateTime? answeredAt,
  }) => FlowCheckIn(
    answeredAt: answeredAt ?? this.answeredAt,
    sleepHours: sleepHours ?? this.sleepHours,
    sleepQuality: sleepQuality ?? this.sleepQuality,
    energy: energy ?? this.energy,
    soreness: soreness ?? this.soreness,
    stress: stress ?? this.stress,
    illness: illness ?? this.illness,
    outsideActivity: outsideActivity ?? this.outsideActivity,
  );

  Map<String, dynamic> toJson() => {
    'answeredAt': AppDateUtils.isoKey(answeredAt),
    'sleepHours': ?sleepHours,
    'sleepQuality': ?sleepQuality,
    'energy': ?energy,
    'soreness': ?soreness,
    'stress': ?stress,
    'illness': illness.name,
    'outsideActivity': ?outsideActivity?.name,
  };

  static int? _itemOf(Object? value) {
    if (value is! num) return null;
    final item = value.round();
    return item < minItem || item > maxItem ? null : item;
  }
}
