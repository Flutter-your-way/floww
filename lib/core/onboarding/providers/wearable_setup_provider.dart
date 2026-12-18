import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';

import '../data/wearable_guides.dart';
import '../models/wearable_device.dart';

enum WearableSetupAction { connect, allowAccess, close, finish }

class WearableSetupStep {
  const WearableSetupStep({
    required this.number,
    required this.title,
    required this.detail,
    required this.isDone,
  });

  final int number;
  final String title;
  final String detail;
  final bool isDone;
}

class WearableSetupProvider extends ChangeNotifier with WidgetsBindingObserver {
  WearableSetupProvider(
    this._health, {
    required this.fromApp,
    OnboardingAnswersService? answers,
    bool? ios,
  }) : _answers = answers ?? OnboardingAnswersService(),
       _ios = ios ?? defaultTargetPlatform == TargetPlatform.iOS {
    _health.addListener(_onHealthChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  final HealthProvider _health;
  final OnboardingAnswersService _answers;
  final bool _ios;
  final bool fromApp;

  WearableDevice? _device;
  bool _isLoading = true;
  bool _needsHelp = false;
  bool _wasSyncing = false;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  WearableDevice? get device => _device;

  bool get _connected => _health.isConnected;
  bool get _hasData => _health.snapshot.hasData;

  String get sourceName => WearableGuides.sourceNameOf(ios: _ios);

  String get title => WearableGuides.titleOf(_device);

  String get subtitle => WearableGuides.subtitleOf(_device, ios: _ios);

  String get deviceSectionLabel => WearableGuides.deviceSectionLabel;

  String get deviceLabel => _device?.title ?? WearableGuides.pickDeviceLabel;

  String get deviceCaption =>
      WearableGuides.deviceCaptionOf(_device, ios: _ios);

  IconData get deviceIcon =>
      WearableGuides.iconOf(_device ?? WearableDevice.other);

  String get changeDeviceLabel => WearableGuides.changeDeviceLabel;

  String get stepsSectionLabel => WearableGuides.stepsSectionLabel;

  String get deviceSheetTitle => WearableGuides.deviceSheetTitle;

  List<WearableDevice> get deviceChoices =>
      WearableDevice.availableOn(ios: _ios);

  IconData iconOf(WearableDevice device) => WearableGuides.iconOf(device);

  List<WearableSetupStep> get steps {
    final prepare = WearableGuides.prepareStep(_device, ios: _ios);
    final allow = WearableGuides.allowStep(ios: _ios);
    return [
      WearableSetupStep(
        number: 1,
        title: prepare.title,
        detail: prepare.detail,
        isDone: _connected,
      ),
      WearableSetupStep(
        number: 2,
        title: allow.title,
        detail: _connected
            ? WearableGuides.allowDoneDetail(ios: _ios)
            : allow.detail,
        isDone: _connected,
      ),
      WearableSetupStep(
        number: 3,
        title: WearableGuides.verifyTitle,
        detail: _verifyDetail,
        isDone: _connected && _hasData,
      ),
    ];
  }

  String get _verifyDetail {
    if (!_connected) return WearableGuides.verifyIdleDetail;
    if (_health.isSyncing) return WearableGuides.verifyCheckingDetail;
    if (_hasData) return _health.snapshot.summaryLabel;
    return WearableGuides.verifyEmptyDetail;
  }

  bool get showTroubleshoot => _connected && _needsHelp && !_hasData;

  String get troubleshootTitle => WearableGuides.troubleshootTitle;

  List<String> get troubleshootTips =>
      WearableGuides.troubleshootTips(_device, ios: _ios);

  bool get canOpenSource => _health.canOpenSource;

  String get openSourceLabel => 'Open $sourceName';

  bool get showCheckAgain => _connected && !_hasData;

  String get checkAgainLabel => 'Check again';

  bool get isChecking => _health.isSyncing;

  bool get showSkip => !fromApp && !_connected;

  String get skipLabel => 'Skip for now';

  WearableSetupAction get primaryAction {
    if (!_connected) return WearableSetupAction.connect;
    if (!fromApp) return WearableSetupAction.finish;
    if (!_health.hasAllPermissions) return WearableSetupAction.allowAccess;
    return WearableSetupAction.close;
  }

  String get primaryLabel => switch (primaryAction) {
    WearableSetupAction.connect => 'Connect $sourceName',
    WearableSetupAction.allowAccess => 'Allow Access',
    WearableSetupAction.close => 'Done',
    WearableSetupAction.finish => 'Continue',
  };

  bool get isConnecting => _health.isConnecting;

  String? get errorMessage => _health.errorMessage;

  Future<void> load() async {
    try {
      _device = WearableDevice.fromTitle(await _answers.loadWearableDevice());
    } catch (e, stackTrace) {
      debugPrint('load wearable device failed: $e\n$stackTrace');
    }
    _isLoading = false;
    _notify();
    if (_connected && !_hasData) unawaited(_health.refresh());
  }

  Future<void> selectDevice(WearableDevice device) async {
    if (_device == device) return;
    _device = device;
    _notify();
    try {
      await _answers.saveWearableDevice(device.title);
    } catch (e, stackTrace) {
      debugPrint('save wearable device failed: $e\n$stackTrace');
    }
  }

  Future<void> connect() => _health.connect();

  Future<bool> allowAccess() => _health.requestAllPermissions();

  Future<void> checkAgain() => _health.refresh();

  Future<void> openSource() => _health.openSource();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_connected && !_hasData) unawaited(_health.refresh());
  }

  void _onHealthChanged() {
    final syncing = _health.isSyncing;
    if (_hasData || !_connected) {
      _needsHelp = false;
    } else if (_wasSyncing && !syncing) {
      _needsHelp = true;
    }
    _wasSyncing = syncing;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _health.removeListener(_onHealthChanged);
    super.dispose();
  }
}
