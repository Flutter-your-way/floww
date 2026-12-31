import 'package:floww/core/health/models/health_prefill.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:floww/core/safety/services/age_policy.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';

import '../models/health_day_totals.dart';
import '../models/health_snapshot.dart';
import '../models/health_vitals.dart';
import '../services/health_log_service.dart';
import '../services/health_service.dart';

enum HealthConnectionStatus { disconnected, connecting, connected, unavailable }

class HealthProvider extends ChangeNotifier {
  HealthProvider(
    this._service, {
    HealthLogService? logService,
    Future<int?> Function()? ageLoader,
  }) : _logService = logService ?? HealthLogService(),
       _ageLoader = ageLoader ?? _storedAge;

  static Future<int?> _storedAge() async {
    final answers = await OnboardingAnswersService().loadAnswers();
    return AgePolicy.ageOf(answers[AgePolicy.birthDateId]);
  }

  final Future<int?> Function() _ageLoader;
  int? _age;
  bool _ageLoaded = false;

  Future<int?> _ageOnce() async {
    if (_ageLoaded) return _age;
    try {
      _age = await _ageLoader();
    } catch (_) {
      _age = null;
    }
    _ageLoaded = true;
    return _age;
  }

  static const String connectedKey = HealthService.connectedKey;
  static const String permissionsVersionKey = 'health_permissions_version';

  final HealthService _service;
  final HealthLogService _logService;

  HealthConnectionStatus _status = HealthConnectionStatus.disconnected;
  HealthSnapshot _snapshot = HealthSnapshot.empty;
  HealthVitals _vitals = HealthVitals.empty;
  bool _hasAllPermissions = false;
  bool _isSyncing = false;
  String? _errorMessage;

  HealthConnectionStatus get status => _status;
  HealthSnapshot get snapshot => _snapshot;
  HealthVitals get vitals => _vitals;
  bool get isSyncing => _isSyncing;
  String? get errorMessage => _errorMessage;

  bool get isConnected => _status == HealthConnectionStatus.connected;
  bool get isConnecting => _status == HealthConnectionStatus.connecting;
  bool get isUnavailable => _status == HealthConnectionStatus.unavailable;

  bool get hasAllPermissions => isConnected && _hasAllPermissions;

  String get sourceName => HealthService.sourceName;

  bool get usesAppleHealth => HealthService.usesAppleHealth;

  String get sourceIcon =>
      usesAppleHealth ? AppImages.appleHealth : AppImages.healthConnectIcon;

  bool get canOpenSource => HealthService.canOpenSourceApp;

  String get connectTitle => 'Connect $sourceName';

  String get connectLabel => 'Connect';

  String get cardTitle => isConnected ? sourceName : connectTitle;

  String get cardSubtitle {
    if (isConnected) return _isSyncing ? 'Syncing…' : 'Connected';
    if (isConnecting || isUnavailable) return statusLabel ?? connectSubtitle;
    return connectSubtitle;
  }

  String get connectSubtitle => 'Better recovery predictions';

  String get viewMoreLabel => 'View more in $sourceName';

  String get badgeLabel => isConnected ? viewMoreLabel : connectTitle;

  Future<void> openSource() => _service.openSourceApp();

  String get syncSubtitle =>
      'WAVE reads your sleep, steps, heart rate, HRV, VO2 max, blood oxygen '
      'and body measurements from your wearables to adapt each day to you.';

  String? get statusLabel {
    if (isConnecting) return 'Waiting for $sourceName…';
    if (isUnavailable) return 'Not available on this device';
    if (!isConnected) return null;
    if (_isSyncing) return 'Syncing…';
    return _snapshot.summaryLabel;
  }

  Future<void> restore() async {
    if (!await _readPersisted()) return;

    if (!await _service.isSupported()) {
      _status = HealthConnectionStatus.unavailable;
      notifyListeners();
      return;
    }

    _status = HealthConnectionStatus.connected;
    notifyListeners();
    await _upgradePermissions();
    await refresh();
  }

  Future<void> syncStatus() async {
    if (isConnecting) return;
    final granted = await _service.grantedStatus();
    if (granted == null || isConnecting || granted == isConnected) return;
    if (granted) {
      _status = HealthConnectionStatus.connected;
      _errorMessage = null;
      await _persist(true);
      notifyListeners();
      unawaited(refresh());
    } else {
      await disconnect();
    }
  }

  Future<HealthPrefill> prefill() async {
    if (!isConnected) await connect();
    if (!isConnected) return HealthPrefill.empty;
    try {
      return await _service.fetchPrefill();
    } catch (e, stackTrace) {
      debugPrint('health prefill failed: $e\n$stackTrace');
      return HealthPrefill.empty;
    }
  }

  Future<List<HealthDayTotals>> pastDays(int days) async =>
      isConnected ? await _service.fetchPastDays(days) : const [];

  Future<void> connect() async {
    if (isConnecting) return;

    _errorMessage = null;
    _status = HealthConnectionStatus.connecting;
    notifyListeners();

    try {
      if (await _service.needsHealthConnectInstall()) {
        _status = HealthConnectionStatus.unavailable;
        _errorMessage =
            'Install $sourceName from the Play Store, then tap Connect again.';
        notifyListeners();
        await _service.installHealthConnect();
        return;
      }

      if (!await _service.isSupported()) {
        _status = HealthConnectionStatus.unavailable;
        _errorMessage = 'Health data is not available on this device.';
        notifyListeners();
        return;
      }

      final granted = await _service.requestPermissions();
      if (!granted) {
        _status = HealthConnectionStatus.disconnected;
        _errorMessage =
            '$sourceName access was not granted. You can enable it later in Settings.';
        notifyListeners();
        return;
      }

      _status = HealthConnectionStatus.connected;
      await _persist(true);
      await _persistPermissionsVersion();
      notifyListeners();
      unawaited(refresh());
    } on HealthServiceException catch (e) {
      _status = HealthConnectionStatus.disconnected;
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  Future<bool> requestAllPermissions() async {
    if (!isConnected) {
      await connect();
      return isConnected;
    }
    _errorMessage = null;
    notifyListeners();
    try {
      final granted = await _service.requestPermissions();
      if (!granted) {
        _errorMessage =
            '$sourceName access was not granted. You can enable it later in Settings.';
        notifyListeners();
        return false;
      }
      await _persistPermissionsVersion();
      notifyListeners();
      unawaited(refresh());
      return true;
    } on HealthServiceException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnect() async {
    _status = HealthConnectionStatus.disconnected;
    _snapshot = HealthSnapshot.empty;
    _vitals = HealthVitals.empty;
    _hasAllPermissions = false;
    _errorMessage = null;
    await _persist(false);
    notifyListeners();
  }

  static const Duration _syncPoll = Duration(milliseconds: 120);

  Future<HealthSnapshot> syncedSnapshot({
    Duration limit = const Duration(seconds: 8),
  }) async {
    unawaited(refresh());
    final waited = Stopwatch()..start();
    while (_isSyncing && waited.elapsed < limit) {
      await Future<void>.delayed(_syncPoll);
    }
    return _snapshot;
  }

  Future<void> refresh() async {
    if (!isConnected || _isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    try {
      final snapshot = await _service.fetchTodaySnapshot(age: await _ageOnce());
      _snapshot = snapshot;
      _errorMessage = null;
      unawaited(_logService.saveSnapshot(snapshot, date: snapshot.syncedAt));
    } on HealthServiceException catch (e) {
      _errorMessage = e.message;
      if (!_isFromToday(_snapshot)) _snapshot = HealthSnapshot.empty;
    }

    try {
      _vitals = await _service.fetchVitals();
    } catch (e, stackTrace) {
      debugPrint('fetch vitals failed: $e\n$stackTrace');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  static bool _isFromToday(HealthSnapshot snapshot) {
    final syncedAt = snapshot.syncedAt;
    return syncedAt != null && AppDateUtils.isSameDay(syncedAt, DateTime.now());
  }

  Future<void> _upgradePermissions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final version = prefs.getInt(permissionsVersionKey) ?? 1;
      if (version >= HealthService.permissionsVersion) {
        _hasAllPermissions = true;
        notifyListeners();
        return;
      }
      if (!await _service.requestPermissions()) return;
      await prefs.setInt(
        permissionsVersionKey,
        HealthService.permissionsVersion,
      );
      _hasAllPermissions = true;
      notifyListeners();
    } on HealthServiceException catch (e) {
      debugPrint('upgrade health permissions failed: ${e.message}');
    } catch (e, stackTrace) {
      debugPrint('upgrade health permissions failed: $e\n$stackTrace');
    }
  }

  Future<void> _persistPermissionsVersion() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        permissionsVersionKey,
        HealthService.permissionsVersion,
      );
      _hasAllPermissions = true;
    } catch (e, stackTrace) {
      debugPrint('persist health permissions version failed: $e\n$stackTrace');
    }
  }

  Future<bool> _readPersisted() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(connectedKey) ?? false;
    } catch (e, stackTrace) {
      debugPrint('read health connection flag failed: $e\n$stackTrace');
      return false;
    }
  }

  Future<void> _persist(bool connected) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(connectedKey, connected);
    } catch (e, stackTrace) {
      debugPrint('persist health connection flag failed: $e\n$stackTrace');
    }
  }
}
