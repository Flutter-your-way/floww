import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';

class DailyFlowEntry {
  const DailyFlowEntry({
    required this.date,
    required this.score,
    required this.workoutScore,
    required this.habitScore,
    required this.nutritionScore,
    this.readinessScore = 0,
    this.isActive,
    this.isRestDay = false,
    this.version = 1,
    this.body,
    this.fuel,
    this.balance,
    this.strainDebit = 0,
    this.state,
    this.wakeState,
    this.confidence,
    this.hasScore = true,
    this.caps = const [],
  });

  const DailyFlowEntry.empty(this.date)
    : score = 0,
      readinessScore = 0,
      workoutScore = 0,
      habitScore = 0,
      nutritionScore = 0,
      isActive = null,
      isRestDay = false,
      version = 1,
      body = null,
      fuel = null,
      balance = null,
      strainDebit = 0,
      state = null,
      wakeState = null,
      confidence = null,
      hasScore = false,
      caps = const [];

  factory DailyFlowEntry.fromJson(Map<String, dynamic> json) => DailyFlowEntry(
    date: DateTime.parse(json['date'] as String),
    score: (json['score'] as num? ?? 0).toInt(),
    workoutScore: (json['workoutScore'] as num? ?? 0).toInt(),
    habitScore: (json['habitScore'] as num? ?? 0).toInt(),
    nutritionScore: (json['nutritionScore'] as num? ?? 0).toInt(),
    readinessScore: (json['readinessScore'] as num? ?? 0).toInt(),
    isActive: json['isActive'] as bool?,
    isRestDay: json['isRestDay'] as bool? ?? false,
    version: (json['version'] as num? ?? 1).toInt(),
    body: (json['body'] as num?)?.toInt(),
    fuel: (json['fuel'] as num?)?.toInt(),
    balance: (json['balance'] as num?)?.toInt(),
    strainDebit: (json['strainDebit'] as num? ?? 0).toInt(),
    state: _modeOf(json['state']),
    wakeState: _modeOf(json['wakeState']),
    confidence: json['confidence'] as String?,
    hasScore: json['hasScore'] as bool? ?? true,
    caps: [
      for (final cap in json['caps'] as List? ?? const [])
        if (cap is String) cap,
    ],
  );

  static const int currentVersion = 2;

  final DateTime date;
  final int score;
  final int workoutScore;
  final int habitScore;
  final int nutritionScore;
  final int readinessScore;
  final bool? isActive;
  final bool isRestDay;
  final int version;
  final int? body;
  final int? fuel;
  final int? balance;
  final int strainDebit;
  final AppThemeMode? state;
  final AppThemeMode? wakeState;
  final String? confidence;
  final bool hasScore;
  final List<String> caps;

  bool get isPillarScore => version >= currentVersion;

  bool get hasActivity =>
      isActive ?? (workoutScore > 0 || habitScore > 0 || nutritionScore > 0);

  AppThemeMode get resolvedState => state ?? AppThemeMode.fromFlowScore(score);

  bool sameValuesAs(DailyFlowEntry other) =>
      score == other.score &&
      workoutScore == other.workoutScore &&
      habitScore == other.habitScore &&
      nutritionScore == other.nutritionScore &&
      readinessScore == other.readinessScore &&
      isActive == other.isActive &&
      isRestDay == other.isRestDay &&
      version == other.version &&
      body == other.body &&
      fuel == other.fuel &&
      balance == other.balance &&
      strainDebit == other.strainDebit &&
      state == other.state &&
      confidence == other.confidence &&
      hasScore == other.hasScore;

  Map<String, dynamic> toJson() => {
    'date': AppDateUtils.dateKey(date),
    'score': score,
    'workoutScore': workoutScore,
    'habitScore': habitScore,
    'nutritionScore': nutritionScore,
    'readinessScore': readinessScore,
    'isActive': ?isActive,
    'isRestDay': isRestDay,
    'version': version,
    'body': ?body,
    'fuel': ?fuel,
    'balance': ?balance,
    'strainDebit': strainDebit,
    'state': ?state?.name,
    'wakeState': ?wakeState?.name,
    'confidence': ?confidence,
    'hasScore': hasScore,
    'caps': caps,
    'updatedAt': AppDateUtils.isoKey(DateTime.now()),
  };

  static AppThemeMode? _modeOf(Object? name) =>
      AppThemeMode.values.asNameMap()[name];
}
