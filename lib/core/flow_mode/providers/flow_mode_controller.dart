import 'dart:async';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:floww/core/flow_mode/models/flow_mode_change.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

class FlowModeController extends ChangeNotifier {
  FlowModeController(this._themeController);

  final ThemeModeController _themeController;

  Timer? _settleTimer;
  Timer? _watchdogTimer;
  Timer? _hydrationTimer;
  FlowModeChange? _activeTransition;
  DateTime? _lastTransitionAt;
  int _transitionCount = 0;
  int? _score;
  AppThemeMode? _state;
  AppThemeMode? _override;
  AppThemeMode? _locked;
  FlowModeReason _reason = FlowModeReason.score;
  bool _hasBaseline = false;
  bool _isHydrating = false;
  bool _isAppActive = true;
  bool _isSuspended = false;
  bool _disposed = false;

  AppThemeMode get mode => _themeController.mode;

  int? get score => _score;

  FlowModeChange? get activeTransition => _activeTransition;

  bool get isTransitioning => _activeTransition != null;

  AppThemeMode? get lockedState => _locked;

  bool get isLocked => _locked != null;

  void lockState(AppThemeMode state) {
    if (_disposed) return;
    _locked = state;
    _settleTimer?.cancel();
  }

  void unlockState() {
    if (_disposed || _locked == null) return;
    _locked = null;
    _scheduleSettle(AppMotion.modeSettleRetry);
  }

  void reportScore(
    int score, {
    AppThemeMode? state,
    AppThemeMode? override,
    FlowModeReason reason = FlowModeReason.score,
  }) {
    if (_disposed || _isSuspended) return;
    _score = score;
    _state = state;
    _override = override;
    _reason = override != null ? FlowModeReason.wave : reason;

    final resolved = _resolve(score);

    if (!_hasBaseline || _isHydrating) {
      _hasBaseline = true;
      _settleTimer?.cancel();
      _applyMode(resolved);
      _holdBaseline();
      return;
    }

    if (resolved == mode && !isTransitioning) {
      _settleTimer?.cancel();
      return;
    }

    _scheduleSettle(AppMotion.modeSettleDebounce);
  }

  void endSession() {
    if (_disposed) return;
    _isSuspended = true;
    _settleTimer?.cancel();
    _watchdogTimer?.cancel();
    _releaseBaseline();
    _score = null;
    _state = null;
    _override = null;
    _hasBaseline = false;
    _lastTransitionAt = null;
    if (_activeTransition == null) return;
    _activeTransition = null;
    notifyListeners();
  }

  void clearAccountMode() {
    if (_disposed) return;
    endSession();
    _applyMode(AppThemeMode.flow);
  }

  void resetSession() {
    if (_disposed) return;
    _isSuspended = false;
    _settleTimer?.cancel();
    _watchdogTimer?.cancel();
    _releaseBaseline();
    _score = null;
    _state = null;
    _override = null;
    _hasBaseline = false;
    _lastTransitionAt = null;

    final transition = _activeTransition;
    if (transition == null) return;
    _activeTransition = null;
    scheduleMicrotask(() {
      if (_disposed) return;
      _applyMode(transition.mode);
      notifyListeners();
    });
  }

  void setAppActive(bool isActive) {
    if (_disposed || _isAppActive == isActive) return;
    _isAppActive = isActive;
    if (isActive) _scheduleSettle(AppMotion.modeSettleRetry);
  }

  void completeTransition() {
    if (_disposed || _activeTransition == null) return;
    _watchdogTimer?.cancel();
    _activeTransition = null;
    _lastTransitionAt = DateTime.now();
    notifyListeners();
    _scheduleSettle(AppMotion.modeSettleRetry);
  }

  void applyTransitionTheme() {
    final transition = _activeTransition;
    if (transition == null || mode == transition.mode) return;
    _applyMode(transition.mode);
  }

  void debugForceTransition(AppThemeMode target) {
    if (!kDebugMode) return;
    if (_disposed || target == mode || isTransitioning) return;
    _settleTimer?.cancel();
    _begin(target);
  }

  void _holdBaseline() {
    _isHydrating = true;
    _hydrationTimer?.cancel();
    _hydrationTimer = Timer(
      AppMotion.modeBaselineQuiet,
      () => _isHydrating = false,
    );
  }

  void _releaseBaseline() {
    _hydrationTimer?.cancel();
    _isHydrating = false;
  }

  void _scheduleSettle(Duration delay) {
    _settleTimer?.cancel();
    _settleTimer = Timer(delay, _settle);
  }

  void _settle() {
    if (_disposed || !_isAppActive) return;

    final score = _score;
    if (score == null) return;

    if (isTransitioning) {
      _scheduleSettle(AppMotion.modeSettleRetry);
      return;
    }

    final resolved = _resolve(score);
    if (resolved == mode) return;

    final remaining = _cooldownRemaining();
    if (remaining > Duration.zero) {
      _scheduleSettle(remaining);
      return;
    }

    _begin(resolved);
  }

  AppThemeMode _resolve(int score) =>
      _locked ?? _override ?? _state ?? AppThemeMode.fromFlowScore(score);

  Duration _cooldownRemaining() {
    final last = _lastTransitionAt;
    if (last == null) return Duration.zero;

    final elapsed = DateTime.now().difference(last);
    final remaining = AppMotion.modeTransitionCooldown - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void _begin(AppThemeMode target) {
    _transitionCount += 1;
    _activeTransition = FlowModeChange(
      previousMode: mode,
      mode: target,
      id: _transitionCount,
      reason: _reason,
    );
    _watchdogTimer?.cancel();
    _watchdogTimer = Timer(AppMotion.modeTransitionWatchdog, _recover);
    notifyListeners();
  }

  void _recover() {
    final transition = _activeTransition;
    if (_disposed || transition == null) return;
    _applyMode(transition.mode);
    _activeTransition = null;
    _lastTransitionAt = DateTime.now();
    notifyListeners();
    _scheduleSettle(AppMotion.modeSettleRetry);
  }

  void _applyMode(AppThemeMode target) {
    if (mode == target) return;
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      unawaited(_themeController.setMode(target));
      return;
    }
    scheduler.addPostFrameCallback((_) {
      if (_disposed || mode == target) return;
      unawaited(_themeController.setMode(target));
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _settleTimer?.cancel();
    _watchdogTimer?.cancel();
    _hydrationTimer?.cancel();
    super.dispose();
  }
}
