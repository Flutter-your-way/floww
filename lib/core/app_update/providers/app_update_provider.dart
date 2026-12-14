import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/core/app_update/models/app_update_config.dart';
import 'package:floww/core/app_update/services/app_update_service.dart';

class AppUpdateProvider extends ChangeNotifier {
  AppUpdateProvider(this._service);

  final AppUpdateService _service;

  StreamSubscription<AppUpdateConfig>? _watch;
  AppUpdateConfig _config = AppUpdateConfig.none;
  bool _opening = false;
  bool _disposed = false;

  AppUpdateConfig get config => _config;
  bool get isRequired => _config.isRequired;
  bool get isOpening => _opening;
  bool get hasStoreUrl => _config.storeUrl.isNotEmpty;

  Future<void> start() async {
    try {
      _apply(await _service.load());
      _watch = _service.watch().listen(
        _apply,
        onError: (Object error) =>
            debugPrint('AppUpdateProvider watch failed: $error'),
      );
      _apply(await _service.refresh());
    } catch (error) {
      debugPrint('AppUpdateProvider start failed: $error');
    }
  }

  @visibleForTesting
  void debugApply(AppUpdateConfig config) => _apply(config);

  Future<void> openStore() async {
    if (_opening || !hasStoreUrl) return;
    _opening = true;
    _notify();
    try {
      await _service.openStore(_config.storeUrl);
    } finally {
      _opening = false;
      _notify();
    }
  }

  void _apply(AppUpdateConfig config) {
    _config = config;
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _watch?.cancel();
    super.dispose();
  }
}
