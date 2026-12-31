import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

typedef EngineMessage = void Function(
    String type, int? id, Map<String, dynamic> data);

/// The page and the line to it. One is kept warm, so the screen opens at once.
class OnboardingEngine {
  OnboardingEngine._() {
    unawaited(_load());
  }

  static const _asset = 'packages/floww_onboarding/assets/onboarding.html';
  static const black = Color(0xFF000000);
  static OnboardingEngine? _warm;

  static void warmUp() => _warm ??= OnboardingEngine._();

  static OnboardingEngine take() {
    final engine = _warm ?? OnboardingEngine._();
    _warm = null;
    return engine;
  }

  late final WebViewController controller = _create();
  final List<(String, int?, Map<String, dynamic>)> _early = [];
  EngineMessage? _listener;

  static WebViewController _create() {
    final params = WebViewPlatform.instance is WebKitWebViewPlatform
        ? WebKitWebViewControllerCreationParams(
            allowsInlineMediaPlayback: true,
            mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
          )
        : const PlatformWebViewControllerCreationParams();
    return WebViewController.fromPlatformCreationParams(params);
  }

  Future<void> _load() async {
    final c = controller;
    await c.setJavaScriptMode(JavaScriptMode.unrestricted);
    await c.setBackgroundColor(black);
    await c.addJavaScriptChannel('FlowwNative', onMessageReceived: _receive);
    await c.setNavigationDelegate(
      NavigationDelegate(
        // The page never goes anywhere: links are opened by the app.
        onNavigationRequest: (r) =>
            r.url.startsWith('file:') || r.url.startsWith('about:')
                ? NavigationDecision.navigate
                : NavigationDecision.prevent,
        // The iPhone can stop the page to free memory. Start it again: the
        // screen puts the person back where they were.
        onWebResourceError: (e) {
          if (e.errorType == WebResourceErrorType.webContentProcessTerminated) {
            unawaited(c.loadFlutterAsset(_asset));
          }
        },
      ),
    );
    if (kDebugMode) {
      await c.setOnConsoleMessage(
          (m) => debugPrint('[floww_onboarding] ${m.message}'));
    }
    await c.enableZoom(false);
    await c.setOverScrollMode(WebViewOverScrollMode.never);
    await c.setVerticalScrollBarEnabled(false);
    await c.setHorizontalScrollBarEnabled(false);
    final platform = c.platform;
    if (platform is AndroidWebViewController) {
      // The design has its own sizes, so the system font scale must not bend it.
      await platform.setTextZoom(100);
      await platform.setMediaPlaybackRequiresUserGesture(false);
    } else if (platform is WebKitWebViewController) {
      await platform.setAllowsBackForwardNavigationGestures(false);
    }
    await c.loadFlutterAsset(_asset);
  }

  void _receive(JavaScriptMessage message) {
    final m = jsonDecode(message.message) as Map<String, dynamic>;
    final type = m['type'] as String;
    final id = (m['id'] as num?)?.toInt();
    final data = m['data'] as Map<String, dynamic>? ?? const {};
    final listener = _listener;
    if (listener == null) {
      _early.add((type, id, data));
    } else {
      listener(type, id, data);
    }
  }

  void listen(EngineMessage listener) {
    _listener = listener;
    for (final (type, id, data) in _early) {
      listener(type, id, data);
    }
    _early.clear();
  }

  void close() {
    _listener = (_, __, ___) {};
    unawaited(controller.loadHtmlString('<html></html>'));
  }

  /// Calls one of the FlowwHost functions in the page.
  Future<void> call(String name, List<Object?> args) => controller.runJavaScript(
      'window.FlowwHost&&FlowwHost.$name(${args.map(jsonEncode).join(',')});');

  /// The system back button. True when the page took care of it.
  Future<bool> back() async {
    final r = await controller.runJavaScriptReturningResult(
        '(window.FlowwHost&&FlowwHost.back())?1:0');
    return r.toString().startsWith('1');
  }
}
