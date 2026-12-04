import 'package:floww/config/theme/app_mode.dart';
import 'package:flutter/foundation.dart';

enum FlowModeReason { score, shortSleep, wave }

@immutable
class FlowModeChange {
  const FlowModeChange({
    required this.previousMode,
    required this.mode,
    required this.id,
    this.reason = FlowModeReason.score,
  });

  final AppThemeMode previousMode;
  final AppThemeMode mode;
  final int id;
  final FlowModeReason reason;

  bool get isAscending => mode.index < previousMode.index;

  bool get isCelebration => mode == AppThemeMode.flow && isAscending;

  @override
  bool operator ==(Object other) =>
      other is FlowModeChange &&
      other.id == id &&
      other.mode == mode &&
      other.previousMode == previousMode &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(id, mode, previousMode, reason);
}

class FlowModeCopy {
  const FlowModeCopy._();

  static const Map<AppThemeMode, String> titles = {
    AppThemeMode.restore: 'RESTORE MODE',
    AppThemeMode.steady: 'STEADY MODE',
    AppThemeMode.flow: 'FLOW MODE',
  };

  static const Map<AppThemeMode, List<String>> _lines = {
    AppThemeMode.flow: [
      "Welcome to your flow state. Let's go!",
      "You're in Flow mode now. You earned this one.",
      "Flow mode unlocked. Today's yours, let's make it count.",
    ],
    AppThemeMode.steady: [
      "I've switched you to Steady mode. Nice and even today.",
      "You're in Steady mode now. Let's keep the rhythm going.",
    ],
    AppThemeMode.restore: [
      "Let's take it easy. I've switched you to Restore mode.",
      "You're in Restore mode now. Recovery is training too.",
    ],
  };

  static const Map<AppThemeMode, String> _shortSleepLines = {
    AppThemeMode.restore:
        "Oh no, you didn't get your sleep in, so I'm switching you to "
        'Restore mode. Gentle day today.',
    AppThemeMode.steady:
        "Oh no, you didn't get your full sleep, so I'm switching you to "
        "Steady mode. We'll keep it light.",
  };

  static const Map<AppThemeMode, String> _waveLines = {
    AppThemeMode.flow: "Done. You're in Flow mode now, let's go!",
    AppThemeMode.steady: "Done. I've put you in Steady mode.",
    AppThemeMode.restore: "Done. I've put you in Restore mode.",
  };

  static String titleOf(AppThemeMode mode) => titles[mode]!;

  static String lineOf(FlowModeChange change) {
    if (change.reason == FlowModeReason.wave) return _waveLines[change.mode]!;
    final sleepLine = change.reason == FlowModeReason.shortSleep
        ? _shortSleepLines[change.mode]
        : null;
    if (sleepLine != null) return sleepLine;
    final lines = _lines[change.mode]!;
    return lines[change.id % lines.length];
  }
}
