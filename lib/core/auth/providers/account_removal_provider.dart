import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:floww/config/utils/streams/switch_map.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class AccountRemovalProvider {
  AccountRemovalProvider(
    this._authService,
    this._authViewModel,
    this._flowModeController,
  );

  final AuthService _authService;
  final AuthViewModel _authViewModel;
  final FlowModeController _flowModeController;

  StreamSubscription<AccountPresence?>? _watch;
  bool _handling = false;

  void start() {
    _watch ??= _authService
        .watchUserId()
        .switchMap<AccountPresence?>(
          (uid) => uid == null
              ? Stream<AccountPresence?>.value(null)
              : _authService.watchAccountPresence(uid),
        )
        .listen(
          (presence) => unawaited(_onPresence(presence)),
          onError: (Object error) =>
              debugPrint('account removal watch failed: $error'),
        );
  }

  Future<void> _onPresence(AccountPresence? presence) async {
    if (presence == null) return;
    if (_handling || AuthService.isDeletingAccount) return;
    if (presence.uid != _authService.currentUid) return;

    if (presence.deletionRequested) return _remove();
    if (presence.exists || presence.fromCache) return;
    if (!await _authService.isSignInGone()) return;
    if (presence.uid != _authService.currentUid) return;
    return _remove();
  }

  Future<void> _remove() async {
    if (_handling) return;
    _handling = true;
    try {
      _flowModeController.clearAccountMode();
      await _authService.clearRemovedAccount();
      await _authViewModel.forgetRemovedAccount();
      if (NavigationService.navigatorKey.currentState != null) {
        unawaited(
          NavigationService.instance.pushAndRemoveUntil(AppRouter.accountSetup),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('account removal failed: $e\n$stackTrace');
    } finally {
      _handling = false;
    }
  }

  void dispose() {
    unawaited(_watch?.cancel());
    _watch = null;
  }
}
