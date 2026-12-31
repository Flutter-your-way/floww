import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/onboarding/models/onboarding_paywall.dart';
import 'package:floww/core/onboarding/models/onboarding_result.dart';
import 'package:floww/core/onboarding/models/onboarding_sign_in.dart';
import 'package:floww/core/onboarding/services/onboarding_engine.dart';
import 'package:floww/core/onboarding/services/onboarding_host.dart';

class OnboardingBridge {
  OnboardingBridge(this._host, this._engine) : _progress = _host.savedProgress;

  final OnboardingHost _host;
  final OnboardingEngine _engine;
  final Stopwatch _sinceDetent = Stopwatch();

  Map<String, dynamic>? _progress;
  double _top = 0;
  double _bottom = 0;
  double _keyboard = 0;
  bool _reducedMotion = false;
  bool _started = false;
  bool _closed = false;

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  void open() => _engine.listen(_receive);

  void close() {
    _closed = true;
    _engine.close();
  }

  void updateLayout({
    required double top,
    required double bottom,
    required double keyboard,
    required bool reducedMotion,
  }) {
    final insetsChanged = top != _top || bottom != _bottom;
    final keyboardChanged = keyboard != _keyboard;
    _top = top;
    _bottom = bottom;
    _keyboard = keyboard;
    _reducedMotion = reducedMotion;
    if (!_started) return;
    if (insetsChanged) _send('insets', [top, bottom]);
    if (keyboardChanged) _send('keyboard', [keyboard]);
  }

  void setPaused(bool paused) {
    if (_started) _send('pause', [paused]);
  }

  Future<bool> back() async => _started && await _engine.back();

  void _send(String name, List<Object?> args) => unawaited(
    _engine
        .call(name, args)
        .catchError(
          (Object e) => debugPrint('onboarding page $name failed: $e'),
        ),
  );

  void _receive(OnboardingMessage message) {
    if (_closed) return;
    final (:type, :id, :data) = message;
    if (id != null) {
      unawaited(_reply(type, id, data));
      return;
    }
    switch (type) {
      case 'ready':
        _started = false;
        unawaited(_start());
      case 'haptic':
        _playHaptic(data['kind'] as String?);
      case 'progress':
        _progress = data;
        _host.onProgress(data);
      case 'link':
        _host.openLink(
          data['to'] == OnboardingLink.terms.name
              ? OnboardingLink.terms
              : OnboardingLink.privacy,
        );
      case 'existingUser':
        _host.onExistingUser();
      case 'underage':
        _progress = null;
        _host.onUnderAge();
      case 'finish':
        _host.onFinished(OnboardingResult(data));
      case 'unsupported':
        _host.onUnsupported();
    }
  }

  Future<void> _start() async {
    final logos = await Future.wait([
      _svgDataUri(AppImages.googleIcon),
      _svgDataUri(AppImages.appleLogo),
    ]);
    if (_closed) return;
    _started = true;
    _send('start', [
      {
        'os': _isAndroid ? 'android' : 'ios',
        'insets': {'top': _top, 'bottom': _bottom},
        'promo': _host.promoMode.id,
        'progress': _progress,
        'signedIn': _host.alreadySignedIn,
        'apple': !_isAndroid,
        'googleLogo': logos.first,
        'appleLogo': logos.last,
        'reducedMotion': _reducedMotion,
      },
    ]);
    final prices = await _loadPrices();
    if (!_closed) _send('prices', [prices]);
  }

  Future<Map<String, Object?>?> _loadPrices() async {
    try {
      final prices = await _host.prices;
      return prices.toJson(PlatformDispatcher.instance.locale.toLanguageTag());
    } catch (e, stack) {
      _report(e, stack, 'while loading the prices');
      return null;
    }
  }

  static Future<String> _svgDataUri(String asset) async {
    final svg = await rootBundle.loadString(asset);
    return 'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';
  }

  Future<void> _reply(String type, int id, Map<String, dynamic> data) async {
    Map<String, Object?> answer;
    try {
      answer = await _answer(type, data);
    } catch (e, stack) {
      answer = const {'ok': false};
      _report(e, stack, 'while answering "$type"');
    }
    if (!_closed) _send('reply', [id, answer]);
  }

  Future<Map<String, Object?>> _answer(
    String type,
    Map<String, dynamic> data,
  ) async => switch (type) {
    'signIn' => (await _host.signIn(
      SignInRequest(
        method: SignInMethod.values.byName(data['method'] as String),
        createAccount: data['mode'] == 'create',
        email: data['email'] as String?,
        password: data['password'] as String?,
      ),
    )).toJson(),
    'resetPassword' => await _resetPassword(data['email'] as String),
    'health' => (await _host.connectHealth()).toJson(),
    'wearable' => (await _host.connectHealth(
      wearable: data['name'] as String?,
    )).toJson(),
    'plan' => (await _host.createPlan(
      data['answers'] as Map<String, dynamic>? ?? const {},
    )).toJson(),
    'notifications' => {'ok': await _host.requestNotifications()},
    'purchase' => (await _host.purchase(
      PaywallPlan.fromId(data['plan']),
    )).toJson(),
    'restore' => (await _host.restorePurchases()).toJson(),
    'redeem' => (await _host.redeemStoreCode()).toJson(),
    _ => const {'ok': false},
  };

  Future<Map<String, Object?>> _resetPassword(String email) async {
    final problem = await _host.resetPassword(email);
    return {'ok': problem == null, 'message': problem};
  }

  void _playHaptic(String? kind) {
    switch (kind) {
      case 'detent':
        if (_sinceDetent.isRunning &&
            _sinceDetent.elapsed < AppMotion.onboardingDetentGap) {
          return;
        }
        _sinceDetent
          ..reset()
          ..start();
        unawaited(HapticManager.selection());
      case 'reveal':
        unawaited(HapticManager.heavy());
      case 'chapter':
        unawaited(HapticManager.medium());
      case _:
        unawaited(HapticManager.light());
    }
  }

  static void _report(Object error, StackTrace stack, String context) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'onboarding',
          context: ErrorDescription(context),
        ),
      );
}
