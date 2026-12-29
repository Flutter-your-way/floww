import 'package:floww/config/entities/health_day_entity.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/core/flow_score/models/floww_day.dart';

class FlowwLabels {
  const FlowwLabels._();

  static const String unknownRecovery = 'Unknown';
  static const String foodUnlock = "Log today's meals to unlock Flowstate";
  static const String guessing = 'WAVE is guessing today';
  static const String checkInPrompt =
      "Do the 10-second check-in to get today's score.";
  static const String checkInAction = 'Check in';
  static const String checkInNudge = 'Morning check-in · takes 10 seconds';
  static const String startingPoint = 'Your starting point';
  static const String doctorLine =
      'Your body has flagged this 3 days running. Check with a doctor.';
  static const String trainingDone =
      "Today's training is done. 15 min of mobility, and the session moves.";

  static String recoveryOf(RecoveryBand? band) => switch (band) {
    RecoveryBand.high => 'High',
    RecoveryBand.moderate => 'Moderate',
    RecoveryBand.low => 'Low',
    null => unknownRecovery,
  };

  static const String _noteBreak = ' · ';
  static const String _noBreakSpace = '\u00A0';
  static final RegExp _lastSpace = RegExp(r' (?=\S+$)');

  static String stackedNote(String note) {
    final at = note.indexOf(_noteBreak);
    if (at < 0) return note;
    final lead = note.substring(0, at).replaceFirst(_lastSpace, _noBreakSpace);
    final detail = note.substring(at + _noteBreak.length);
    return '$lead\n'
        '${detail[0].toUpperCase()}${detail.substring(1)}';
  }

  static String learning(int day) =>
      'WAVE is learning you · day $day of ${FlowwRules.learningDays}';

  static String tone(AppThemeMode state) => switch (state) {
    AppThemeMode.flow => 'Green light. Today we push.',
    AppThemeMode.steady => 'Solid day. Quality reps.',
    AppThemeMode.restore => 'Recovery is training today.',
  };

  static String? noteOf(FlowwDay day) {
    if (day.seeDoctor) return doctorLine;
    if (day.trainingDone) return trainingDone;
    if (day.foodUnlock) return foodUnlock;
    final learning = day.learningDay;
    if (learning != null) return FlowwLabels.learning(learning);
    if (day.confidence == FlowConfidence.low && day.hasScore) return guessing;
    return null;
  }

  static String reasonOf(FlowDriverKind kind, FlowwDay day, HealthDayLog? log) {
    final body = day.body;
    return switch (kind) {
      FlowDriverKind.hardStop => 'Fever or illness below the neck',
      FlowDriverKind.illness => 'Cold symptoms above the neck',
      FlowDriverKind.hrv => _hrvReason(body.hrvChangePercent),
      FlowDriverKind.sleep => _sleepReason(log),
      FlowDriverKind.restingHeartRate => _restingReason(
        body.restingHeartRateDelta,
      ),
      FlowDriverKind.checkIn => 'Your morning check-in',
      FlowDriverKind.protein => 'Protein is short of target',
      FlowDriverKind.calories => 'Calories are off target',
      FlowDriverKind.water => 'Water is under target',
      FlowDriverKind.mealQuality => 'Meal quality is low',
      FlowDriverKind.load => _loadReason(day.balance),
      FlowDriverKind.habits => 'Steps target missed this week',
      FlowDriverKind.strain => _strainReason(day.strain),
      FlowDriverKind.missingFood => 'No meals logged for 3 days',
      FlowDriverKind.missingBody => 'No recovery data yet today',
    };
  }

  static String suggestionOf(FlowDriverKind kind) => switch (kind) {
    FlowDriverKind.hardStop =>
      'Full rest today. Back to training after 24 h fever-free.',
    FlowDriverKind.illness => 'Keep it light today and skip any tests.',
    FlowDriverKind.sleep => 'Go to bed 30 min earlier tonight.',
    FlowDriverKind.hrv || FlowDriverKind.restingHeartRate =>
      'Easy day, extra water and an early night.',
    FlowDriverKind.checkIn => 'Keep today easy and protect tonight’s sleep.',
    FlowDriverKind.protein ||
    FlowDriverKind.calories => 'Close the gap with a protein-rich meal.',
    FlowDriverKind.water => 'Spread a few glasses of water through the day.',
    FlowDriverKind.mealQuality => 'Pick a whole-food meal next.',
    FlowDriverKind.load => 'Take an extra rest day or a lighter week.',
    FlowDriverKind.habits => 'Hit your steps target today.',
    FlowDriverKind.strain => 'Recovery meal, more water, mobility tonight.',
    FlowDriverKind.missingFood => foodUnlock,
    FlowDriverKind.missingBody => 'Do the 10-second check-in.',
  };

  static String _hrvReason(int? change) {
    if (change == null || change >= 0) return 'HRV is below your norm';
    return 'HRV ${-change}% under your norm';
  }

  static String _sleepReason(HealthDayLog? log) {
    final minutes = log?.sleepMinutes ?? 0;
    if (minutes <= 0) return 'Short sleep last night';
    final hours = minutes ~/ Duration.minutesPerHour;
    final rest = minutes % Duration.minutesPerHour;
    return 'Slept ${hours}h ${rest}m last night';
  }

  static String _restingReason(int? delta) {
    if (delta == null || delta <= 0) return 'Resting HR is up';
    return 'Resting HR +$delta bpm over your norm';
  }

  static String _loadReason(BalanceReading balance) {
    final ratio = balance.ratio;
    if (ratio == null) return 'Training load is uneven';
    if (ratio < FlowwRules.ratioLow) return 'Training load is below your norm';
    return 'Training load spiked this week';
  }

  static String _strainReason(StrainReading strain) {
    final minutes = strain.unplannedMinutes;
    if (minutes <= 0) return 'Outside activity today';
    return '$minutes min of outside activity today';
  }
}
