import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/core/guide/providers/guide_controller.dart';
import 'package:floww/core/guide/services/guide_service.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'fake_services.dart';

class FakeGuideService extends GuideService {
  FakeGuideService({Set<GuideSection>? seen})
    : _seen = seen ?? GuideSection.values.toSet();

  Set<GuideSection> _seen;

  @override
  Future<Set<GuideSection>> loadSeen() async => _seen;

  @override
  Future<void> saveSeen(Set<GuideSection> seen) async => _seen = seen;

  @override
  Future<void> reset() async => _seen = {};
}

PremiumAccessProvider activePremiumAccess() => PremiumAccessProvider(
  FakePremiumService(
    subscription: buildSubscription(
      startedAt: DateTime.now().subtract(const Duration(days: 10)),
      renewsOn: DateTime.now().add(const Duration(days: 20)),
    ),
  ),
)..start();

class TestApp extends StatelessWidget {
  const TestApp({
    super.key,
    required this.home,
    this.mode = AppThemeMode.flow,
    this.premium,
    this.navigatorKey,
    this.safety,
    this.onGenerateRoute,
  });

  final Widget home;
  final AppThemeMode mode;
  final PremiumAccessProvider? premium;
  final GlobalKey<NavigatorState>? navigatorKey;
  final SafetyProvider? safety;
  final RouteFactory? onGenerateRoute;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeModeController(mode);
    final access = premium ?? PremiumAccessProvider(FakePremiumService());
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider(create: (_) => FlowModeController(theme)),
        ChangeNotifierProvider(create: (_) => AuthViewModel(FakeAuthService())),
        ChangeNotifierProvider.value(value: access),
        ChangeNotifierProvider.value(value: safety ?? SafetyProvider()),
        ChangeNotifierProvider(
          create: (_) => GuideController(FakeGuideService(), access),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.buildTheme(mode),
        navigatorKey: navigatorKey,
        onGenerateRoute:
            onGenerateRoute ??
            (settings) => MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const SizedBox.shrink(),
            ),
        home: home,
      ),
    );
  }
}
