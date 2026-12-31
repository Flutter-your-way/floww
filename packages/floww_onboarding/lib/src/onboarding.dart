import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'engine.dart';
import 'handler.dart';
import 'models.dart';

/// The whole FLOWW onboarding, from "Hi, I'm WAVE" to the member card.
///
/// Give it the full screen, without an app bar or a SafeArea around it. If it
/// sits in a Scaffold, set `resizeToAvoidBottomInset: false`.
class FlowwOnboarding extends StatefulWidget {
  const FlowwOnboarding({
    super.key,
    required this.handler,
    required this.prices,
    this.promoMode = PromoMode.ticket,
    this.savedProgress,
    this.alreadySignedIn = false,
    this.paywallCanClose = true,
    this.dictation = false,
    this.showGoogle = true,
    this.showApple,
    this.googleLogoAsset,
    this.appleLogoAsset,
    this.onSystemBack,
  });

  final FlowwOnboardingHandler handler;

  /// From the store. The onboarding opens right away and only the paywall waits
  /// for this. If it fails, or takes more than 15 seconds at the paywall, the
  /// paywall is skipped and the result says `subscribed: false`.
  final Future<FlowwPrices> prices;
  final PromoMode promoMode;

  /// From [FlowwOnboardingHandler.onProgress], to carry on where someone left.
  final FlowwProgress? savedProgress;

  /// Skips the hello, the three modes and the account screens.
  final bool alreadySignedIn;

  /// False hides the X on the paywall.
  final bool paywallCanClose;

  /// Shows the microphone on "What made you start today?".
  final bool dictation;
  final bool showGoogle;

  /// On for iPhone and off for Android unless you say otherwise.
  final bool? showApple;

  /// The official marks (png, webp or svg) from Google and Apple, as Flutter
  /// asset paths. Both companies ask for their own logo on these buttons.
  final String? googleLogoAsset;
  final String? appleLogoAsset;

  /// Android back on the first screen or the paywall. Leaves the app by default.
  final VoidCallback? onSystemBack;

  /// Loads the page in the background so it opens at once. Call it on your
  /// splash screen, after `WidgetsFlutterBinding.ensureInitialized()`.
  static void warmUp() => OnboardingEngine.warmUp();

  @override
  State<FlowwOnboarding> createState() => _FlowwOnboardingState();
}

class _FlowwOnboardingState extends State<FlowwOnboarding>
    with WidgetsBindingObserver {
  final OnboardingEngine _engine = OnboardingEngine.take();
  Map<String, dynamic>? _progress;
  EdgeInsets? _padding;
  double _keyboard = 0;
  bool _started = false;
  DateTime _lastTick = DateTime.fromMillisecondsSinceEpoch(0);

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _progress = widget.savedProgress?.toJson();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _engine.listen(_onMessage);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final padding = MediaQuery.viewPaddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    if (_started && padding != _padding) {
      _send('insets', [padding.top, padding.bottom]);
    }
    if (_started && keyboard != _keyboard) _send('keyboard', [keyboard]);
    _padding = padding;
    _keyboard = keyboard;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_started) return;
    if (state == AppLifecycleState.resumed) _send('pause', [false]);
    if (state == AppLifecycleState.paused) _send('pause', [true]);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _engine.close();
    super.dispose();
  }

  void _send(String name, List<Object?> args) {
    unawaited(_engine.call(name, args).catchError((Object e) {
      debugPrint('[floww_onboarding] $name: $e');
    }));
  }

  Future<void> _start() async {
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final logos = await Future.wait([
      _dataUri(widget.googleLogoAsset),
      _dataUri(widget.appleLogoAsset),
    ]);
    if (!mounted) return;
    final padding = _padding ?? EdgeInsets.zero;
    _started = true;
    _send('start', [
      {
        'os': _android ? 'android' : 'ios',
        'insets': {'top': padding.top, 'bottom': padding.bottom},
        'promo': switch (widget.promoMode) {
          PromoMode.ticket => 'ticket',
          PromoMode.storeSheet => 'store',
          PromoMode.off => 'off',
        },
        'progress': _progress,
        'signedIn': widget.alreadySignedIn,
        'paywallClose': widget.paywallCanClose,
        'dictation': widget.dictation,
        'google': widget.showGoogle,
        'apple': widget.showApple ?? !_android,
        'googleLogo': logos[0],
        'appleLogo': logos[1],
        'reducedMotion': MediaQuery.disableAnimationsOf(context),
      },
    ]);
    Map<String, Object?>? prices;
    try {
      prices = (await widget.prices).toJson(locale.toLanguageTag());
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(
        exception: e,
        stack: s,
        library: 'floww_onboarding',
        context: ErrorDescription('while loading the prices'),
      ));
    }
    if (mounted) _send('prices', [prices]);
  }

  static Future<String?> _dataUri(String? asset) async {
    if (asset == null) return null;
    final bytes = await rootBundle.load(asset);
    final type = switch (asset.split('.').last.toLowerCase()) {
      'svg' => 'svg+xml',
      'jpg' || 'jpeg' => 'jpeg',
      'webp' => 'webp',
      _ => 'png',
    };
    final data = bytes.buffer.asUint8List(
        bytes.offsetInBytes, bytes.lengthInBytes);
    return 'data:image/$type;base64,${base64Encode(data)}';
  }

  void _onMessage(String type, int? id, Map<String, dynamic> data) {
    if (!mounted) return;
    if (id != null) {
      unawaited(_answer(type, id, data));
      return;
    }
    final h = widget.handler;
    switch (type) {
      case 'ready':
        _started = false;
        unawaited(_start());
      case 'haptic':
        _haptic(data['kind'] as String?);
      case 'progress':
        _progress = data;
        h.onProgress(FlowwProgress(data));
      case 'link':
        h.openLink(
            data['to'] == 'terms' ? FlowwLink.terms : FlowwLink.privacy);
      case 'dictateStop':
        h.stopDictation();
      case 'existingUser':
        h.onExistingUser();
      case 'underage':
        _progress = null;
        h.onUnderAge();
      case 'finish':
        h.onFinished(FlowwOnboardingResult(data));
      case 'unsupported':
        h.onUnsupported();
    }
  }

  Future<void> _answer(String type, int id, Map<String, dynamic> data) async {
    Map<String, Object?> reply;
    try {
      reply = await _ask(type, data);
    } catch (e, s) {
      reply = {'ok': false};
      FlutterError.reportError(FlutterErrorDetails(
        exception: e,
        stack: s,
        library: 'floww_onboarding',
        context: ErrorDescription('while answering "$type"'),
      ));
    }
    if (mounted) _send('reply', [id, reply]);
  }

  Future<Map<String, Object?>> _ask(
      String type, Map<String, dynamic> data) async {
    final h = widget.handler;
    switch (type) {
      case 'signIn':
        final r = await h.signIn(SignInRequest(
          method: SignInMethod.values.byName(data['method'] as String),
          createAccount: data['mode'] == 'create',
          email: data['email'] as String?,
          password: data['password'] as String?,
        ));
        return r.toJson();
      case 'resetPassword':
        final problem = await h.resetPassword(data['email'] as String);
        return {'ok': problem == null, 'message': problem};
      case 'health':
        return (await h.connectHealth()).toJson();
      case 'wearable':
        return (await h.connectHealth(wearable: data['name'] as String?))
            .toJson();
      case 'plan':
        return (await h.createPlan(
          data['answers'] as Map<String, dynamic>? ?? const {},
        ))
            .toJson();
      case 'notifications':
        return {'ok': await h.requestNotifications()};
      case 'promo':
        return (await h.checkPromo(
          data['code'] as String,
          FlowwPlan.fromId(data['plan']) ?? FlowwPlan.yearly,
        ))
            .toJson();
      case 'purchase':
        return (await h.purchase(
          FlowwPlan.fromId(data['plan']) ?? FlowwPlan.yearly,
          promoCode: data['promo'] as String?,
        ))
            .toJson();
      case 'restore':
        return (await h.restorePurchases()).toJson();
      case 'redeem':
        return (await h.redeemStoreCode()).toJson();
      case 'dictate':
        final text = await h.dictate();
        return {
          'ok': text != null && text.trim().isNotEmpty,
          'cancelled': text == null,
          'text': text,
        };
    }
    return {'ok': false};
  }

  void _haptic(String? kind) {
    switch (kind) {
      case 'detent':
        // Wheels can send many of these: one every 30 ms is all a finger feels.
        final now = DateTime.now();
        if (now.difference(_lastTick).inMilliseconds < 30) return;
        _lastTick = now;
        unawaited(HapticFeedback.selectionClick());
      case 'reveal':
        unawaited(HapticFeedback.heavyImpact());
      case 'chapter':
        unawaited(HapticFeedback.mediumImpact());
      default:
        unawaited(HapticFeedback.lightImpact());
    }
  }

  Future<void> _back() async {
    if (_started && await _engine.back()) return;
    if (!mounted) return;
    final leave = widget.onSystemBack;
    if (leave != null) {
      leave();
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: const Color(0x00000000),
          systemNavigationBarColor: const Color(0x00000000),
          systemNavigationBarContrastEnforced: false,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: ColoredBox(
          color: OnboardingEngine.black,
          child: SizedBox.expand(
            child: WebViewWidget(controller: _engine.controller),
          ),
        ),
      ),
    );
  }
}
