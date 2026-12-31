import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'package:floww/config/constants/app_pages.dart';

typedef OnboardingMessage = ({String type, int? id, Map<String, dynamic> data});

class OnboardingEngine {
  OnboardingEngine._() {
    unawaited(_load());
  }

  static const String _channel = 'FlowwNative';
  static const String _page = 'window.FlowwHost';
  static const int _designTextZoom = 100;

  static OnboardingEngine? _warm;

  static void warmUp() => _warm ??= OnboardingEngine._();

  static OnboardingEngine take() {
    final engine = _warm ?? OnboardingEngine._();
    _warm = null;
    return engine;
  }

  late final WebViewController controller = _create();
  final List<OnboardingMessage> _early = [];
  void Function(OnboardingMessage message)? _listener;

  static WebViewController _create() =>
      WebViewController.fromPlatformCreationParams(
        WebViewPlatform.instance is WebKitWebViewPlatform
            ? WebKitWebViewControllerCreationParams(
                allowsInlineMediaPlayback: true,
                mediaTypesRequiringUserAction: const {},
              )
            : const PlatformWebViewControllerCreationParams(),
      );

  Future<void> _load() async {
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.addJavaScriptChannel(
      _channel,
      onMessageReceived: _receive,
    );
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _stayOnPage,
        onWebResourceError: _reloadIfTerminated,
      ),
    );
    if (kDebugMode) {
      await controller.setOnConsoleMessage(
        (message) => debugPrint('onboarding page: ${message.message}'),
      );
    }
    await controller.enableZoom(false);
    await controller.setOverScrollMode(WebViewOverScrollMode.never);
    await controller.setVerticalScrollBarEnabled(false);
    await controller.setHorizontalScrollBarEnabled(false);
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      await platform.setTextZoom(_designTextZoom);
      await platform.setMediaPlaybackRequiresUserGesture(false);
    } else if (platform is WebKitWebViewController) {
      await platform.setAllowsBackForwardNavigationGestures(false);
    }
    await _open();
  }

  Future<void> _open() => controller.loadFlutterAsset(AppPages.onboarding);

  static NavigationDecision _stayOnPage(NavigationRequest request) =>
      request.url.startsWith('file:') || request.url.startsWith('about:')
      ? NavigationDecision.navigate
      : NavigationDecision.prevent;

  void _reloadIfTerminated(WebResourceError error) {
    if (error.errorType == WebResourceErrorType.webContentProcessTerminated) {
      unawaited(_open());
    }
  }

  void _receive(JavaScriptMessage raw) {
    final json = jsonDecode(raw.message) as Map<String, dynamic>;
    final message = (
      type: json['type'] as String,
      id: (json['id'] as num?)?.toInt(),
      data: json['data'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
    final listener = _listener;
    listener == null ? _early.add(message) : listener(message);
  }

  void listen(void Function(OnboardingMessage message) listener) {
    _listener = listener;
    _early
      ..forEach(listener)
      ..clear();
  }

  Future<void> setBackdrop(Color color) => controller.setBackgroundColor(color);

  Future<void> call(String name, List<Object?> args) =>
      controller.runJavaScript(
        '$_page&&$_page.$name(${args.map(jsonEncode).join(',')});',
      );

  Future<bool> back() async {
    final handled = await controller.runJavaScriptReturningResult(
      '($_page&&$_page.back())?1:0',
    );
    return handled.toString().startsWith('1');
  }

  void close() {
    _listener = (_) {};
    unawaited(controller.loadHtmlString('<html></html>'));
  }
}
