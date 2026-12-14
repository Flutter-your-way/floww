import 'package:floww/config/theme/app_mode.dart';

enum RecoveryBand { low, moderate, high }

enum FlowConfidence { low, medium, high }

enum BodySignal { hrv, sleep, restingHeartRate }

enum BodySource { wearable, checkIn, performance }

enum FlowCap {
  hardStop,
  warning,
  checkInLow,
  aboveNeck,
  loadSpike,
  noFood,
  lowConfidence,
  firstDay,
  backFromBreak,
  restoreStreak,
  riseLimit,
  noData,
}

enum FlowDriverKind {
  hardStop,
  illness,
  hrv,
  sleep,
  restingHeartRate,
  checkIn,
  protein,
  calories,
  water,
  mealQuality,
  load,
  habits,
  strain,
  missingFood,
  missingBody,
}

class FlowDriver {
  const FlowDriver(this.kind, this.cost);

  final FlowDriverKind kind;
  final double cost;
}

class BodyReading {
  const BodyReading({
    this.score,
    this.source,
    this.hrv,
    this.sleep,
    this.restingHeartRate,
    this.warnings = const {},
    this.checkInPenalty = 0,
    this.checkInCap = false,
    this.illness = false,
    this.aboveNeck = false,
    this.hrvChangePercent,
    this.restingHeartRateDelta,
  });

  static const BodyReading empty = BodyReading();

  final int? score;
  final BodySource? source;
  final int? hrv;
  final int? sleep;
  final int? restingHeartRate;
  final Set<BodySignal> warnings;
  final int checkInPenalty;
  final bool checkInCap;
  final bool illness;
  final bool aboveNeck;
  final int? hrvChangePercent;
  final int? restingHeartRateDelta;

  bool get hasData => score != null;
}

class FuelReading {
  const FuelReading({
    this.score,
    this.protein = 0,
    this.calories = 0,
    this.water = 0,
    this.mealQuality,
    this.logged = false,
  });

  static const FuelReading empty = FuelReading();

  final int? score;
  final int protein;
  final int calories;
  final int water;
  final int? mealQuality;
  final bool logged;
}

class BalanceReading {
  const BalanceReading({
    this.score,
    this.load,
    this.habits,
    this.ratio,
    this.spike = false,
  });

  static const BalanceReading empty = BalanceReading();

  final int? score;
  final int? load;
  final int? habits;
  final double? ratio;
  final bool spike;
}

class StrainReading {
  const StrainReading({this.ratio, this.debit = 0, this.unplannedMinutes = 0});

  static const StrainReading none = StrainReading();

  final double? ratio;
  final int debit;
  final int unplannedMinutes;

  bool get trainingDone => debit >= FlowwRules.trainingDoneDebit;
}

class FlowwDay {
  const FlowwDay({
    required this.state,
    required this.confidence,
    required this.body,
    required this.fuel,
    required this.balance,
    required this.strain,
    this.score,
    this.caps = const [],
    this.drivers = const [],
    this.hardStop = false,
    this.seeDoctor = false,
    this.learningDay,
  });

  static const FlowwDay empty = FlowwDay(
    state: AppThemeMode.steady,
    confidence: FlowConfidence.low,
    body: BodyReading.empty,
    fuel: FuelReading.empty,
    balance: BalanceReading.empty,
    strain: StrainReading.none,
    caps: [FlowCap.noData],
  );

  final int? score;
  final AppThemeMode state;
  final FlowConfidence confidence;
  final BodyReading body;
  final FuelReading fuel;
  final BalanceReading balance;
  final StrainReading strain;
  final List<FlowCap> caps;
  final List<FlowDriver> drivers;
  final bool hardStop;
  final bool seeDoctor;
  final int? learningDay;

  RecoveryBand? get recoveryBand {
    final value = body.score;
    return value == null ? null : FlowwRules.recoveryBandOf(value);
  }

  bool get hasScore => score != null;

  bool get needsCheckIn => caps.contains(FlowCap.noData) || !body.hasData;

  bool get foodUnlock => caps.contains(FlowCap.noFood);

  bool get trainingDone => strain.trainingDone;

  bool get isFlowstate =>
      (score ?? 0) >= FlowwRules.flowFloor &&
      (body.score ?? 0) >= FlowwRules.flowFloor &&
      confidence == FlowConfidence.high;

  List<FlowDriver> get topDrivers =>
      drivers.take(FlowwRules.reasonsShown).toList();
}

class FlowwRules {
  const FlowwRules._();

  static const int version = 2;

  static const double bodyWeight = 0.5;
  static const double fuelWeight = 0.25;
  static const double balanceWeight = 0.25;

  static const int flowFloor = 75;
  static const int steadyFloor = 45;

  static const double hrvWeight = 0.4;
  static const double sleepWeight = 0.35;
  static const double restingHeartRateWeight = 0.25;

  static const int bandTop = 100;
  static const int bandGood = 80;
  static const int bandFair = 55;
  static const int bandPoor = 30;
  static const int warningPoints = 10;

  static const double defaultSleepNeedHours = 8;
  static const int warningSleepMinutes = 300;
  static const int sleepGoodPercent = 85;
  static const int sleepFairPercent = 70;

  static const int restingWindowDays = 14;
  static const int restingGood = 3;
  static const int restingFair = 5;
  static const int restingPoor = 7;

  static const int hrvWindowDays = 7;
  static const int hrvBaselineDays = 60;
  static const int hrvMinNights = 3;
  static const int hrvSdNights = 14;
  static const double hrvGoodSd = 0.5;
  static const double hrvFairSd = 1;
  static const double hrvPoorSd = 1.5;
  static const double hrvNightWarningSd = 2;
  static const int hrvTopPercent = 5;
  static const int hrvGoodPercent = -5;
  static const int hrvFairPercent = -15;
  static const int hrvPoorPercent = -25;

  static const int baselineMinValues = 3;
  static const int staleHours = 36;

  static const int checkInEnergyPenalty = 15;
  static const int checkInSorenessPenalty = 10;
  static const int checkInScale = 20;
  static const int checkInSpamMargin = 15;
  static const int checkInNoSessionCap = 75;

  static const int performanceTop = 75;
  static const int performanceMid = 60;
  static const int performanceLow = 40;
  static const double performanceFullShare = 0.95;
  static const double performanceRepsShare = 0.8;
  static const int performanceSessions = 2;

  static const double proteinWeight = 0.4;
  static const double caloriesWeight = 0.3;
  static const double waterWeight = 0.2;
  static const double mealQualityWeight = 0.1;
  static const double proteinFullShare = 0.9;
  static const double waterFullShare = 0.9;
  static const double calorieBand = 0.15;
  static const double calorieUnderZero = 0.25;
  static const double calorieOverZero = 0.5;
  static const double fuelLoggedShare = 0.5;
  static const int maxMealQuality = 10;
  static const int foodWindowDays = 3;

  static const double loadWeight = 0.7;
  static const double habitsWeight = 0.3;
  static const double acuteLambda = 2 / 8;
  static const double chronicLambda = 2 / 29;
  static const int loadWindowDays = 42;
  static const int planWindowDays = 28;
  static const double ratioLow = 0.8;
  static const double ratioHigh = 1.3;
  static const double ratioSpike = 1.5;
  static const int loadUnder = 80;
  static const int loadHigh = 60;
  static const int loadSpike = 20;
  static const int habitWindowDays = 7;
  static const int habitHitDays = 4;
  static const double defaultStepsTarget = 10000;

  static const int defaultEffort = 6;
  static const int trimpPerMinute = 2;
  static const int plannedSessions = 5;
  static const double strainLight = 0.3;
  static const double strainMid = 0.7;
  static const double strainHeavy = 1.2;
  static const int strainLightDebit = 10;
  static const int strainMidDebit = 20;
  static const int trainingDoneDebit = 30;

  static const int learningDays = 14;
  static const int loadHistoryDays = 7;
  static const int breakDays = 5;
  static const int restoreStreakDays = 2;
  static const int doctorStreakDays = 3;
  static const int reasonsShown = 2;

  static AppThemeMode stateOf(int score) {
    if (score >= flowFloor) return AppThemeMode.flow;
    if (score >= steadyFloor) return AppThemeMode.steady;
    return AppThemeMode.restore;
  }

  static RecoveryBand recoveryBandOf(int body) {
    if (body >= flowFloor) return RecoveryBand.high;
    if (body >= steadyFloor) return RecoveryBand.moderate;
    return RecoveryBand.low;
  }

  static int rankOf(AppThemeMode state) => switch (state) {
    AppThemeMode.restore => 0,
    AppThemeMode.steady => 1,
    AppThemeMode.flow => 2,
  };

  static AppThemeMode lower(AppThemeMode a, AppThemeMode b) =>
      rankOf(a) <= rankOf(b) ? a : b;

  static AppThemeMode raisedOnce(AppThemeMode state) => switch (state) {
    AppThemeMode.restore => AppThemeMode.steady,
    _ => AppThemeMode.flow,
  };

  static AppThemeMode? stateNamed(Object? name) =>
      AppThemeMode.values.asNameMap()[name];
}
