import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/core/onboarding/services/onboarding_bridge.dart';
import 'package:floww/core/onboarding/services/onboarding_engine.dart';
import 'package:floww/core/onboarding/services/onboarding_host.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.host});

  final OnboardingHost host;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with WidgetsBindingObserver {
  final OnboardingEngine _engine = OnboardingEngine.take();
  late final OnboardingBridge _bridge = OnboardingBridge(widget.host, _engine);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bridge.open();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final padding = MediaQuery.viewPaddingOf(context);
    unawaited(_engine.setBackdrop(context.colors.onboardingBackdrop));
    _bridge.updateLayout(
      top: padding.top,
      bottom: padding.bottom,
      keyboard: MediaQuery.viewInsetsOf(context).bottom,
      reducedMotion: MediaQuery.disableAnimationsOf(context),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _bridge.setPaused(false);
    if (state == AppLifecycleState.paused) _bridge.setPaused(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bridge.close();
    super.dispose();
  }

  Future<void> _back() async {
    if (await _bridge.back() || !mounted) return;
    await SystemNavigator.pop();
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
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarContrastEnforced: false,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: WebViewWidget(controller: _engine.controller),
      ),
    );
  }
}
