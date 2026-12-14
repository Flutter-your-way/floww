enum AppThemeMode {
  flow,
  steady,
  restore;

  static const int steadyFloor = 45;
  static const int flowFloor = 75;

  static const AppThemeMode? forcedMode = null;

  static AppThemeMode fromFlowScore(int score) {
    final forced = forcedMode;
    if (forced != null) return forced;
    if (score >= flowFloor) return AppThemeMode.flow;
    if (score >= steadyFloor) return AppThemeMode.steady;
    return AppThemeMode.restore;
  }
}
