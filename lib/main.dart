import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:floww/config/utils/notifications/notification_tones.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/utils/effects/glass_lens_shader.dart';
import 'package:floww/config/utils/effects/liquid_glass_shader.dart';
import 'package:floww/config/utils/effects/liquid_glass_lens_shader.dart';
import 'package:floww/config/utils/effects/orb_shader.dart';
import 'package:floww/core/app_update/providers/app_update_provider.dart';
import 'package:floww/core/app_update/services/app_update_service.dart';
import 'package:floww/core/app_update/widgets/app_update_gate.dart';
import 'package:floww/core/auth/providers/account_removal_provider.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/flow_mode/views/flow_mode_transition_host.dart';
import 'package:floww/core/guide/providers/guide_controller.dart';
import 'package:floww/core/guide/services/guide_service.dart';
import 'package:floww/core/habits/providers/habit_reminder_provider.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/health/services/health_service.dart';
import 'package:floww/core/home/providers/daily_metrics_selection_provider.dart';
import 'package:floww/core/nutrition/providers/food_photo_provider.dart';
import 'package:floww/core/nutrition/services/food_image_service.dart';
import 'package:floww/core/onboarding/services/onboarding_engine.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/core/premium/services/store_purchase_service.dart';
import 'package:floww/core/safety/providers/safety_provider.dart';
import 'package:floww/core/settings/providers/bedtime_reminder_provider.dart';
import 'package:floww/core/training_content/providers/training_content_provider.dart';
import 'package:floww/core/training_content/services/training_content_service.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config/theme/app_theme.dart';
import 'config/theme/theme_controller.dart';
import 'navigation/app_router.dart';
import 'navigation/services/navigation_service.dart';
import 'navigation/router_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefsFuture = SharedPreferences.getInstance();
  await Future.wait([
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    LiquidGlassShader.preload(),
    GlassLensShader.preload(),
    LiquidGlassLensShader.preload(),
    NotificationTones.load(),
    OrbShader.preload(),
  ]);
  if (FirebaseAuth.instance.currentUser == null) OnboardingEngine.warmUp();
  await StorePurchaseService.instance.configure(
    uid: FirebaseAuth.instance.currentUser?.uid,
  );
  final prefs = await prefsFuture;
  final saved = AppThemeMode.values.firstWhere(
    (e) => e.name == (prefs.getString('app_theme_mode') ?? 'flow'),
    orElse: () => AppThemeMode.flow,
  );
  TrainingContentService.restore(prefs);
  runApp(MainApp(initialMode: saved));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.initialMode});

  final AppThemeMode initialMode;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeModeController(initialMode)),
        ChangeNotifierProxyProvider<ThemeModeController, FlowModeController>(
          create: (context) =>
              FlowModeController(context.read<ThemeModeController>()),
          update: (_, _, controller) => controller!,
        ),
        ChangeNotifierProvider(
          create: (_) => AppUpdateProvider(AppUpdateService())..start(),
          lazy: false,
        ),
        ChangeNotifierProvider(create: (_) => AuthViewModel(AuthService())),
        Provider(
          create: (context) => AccountRemovalProvider(
            AuthService(),
            context.read<AuthViewModel>(),
            context.read<FlowModeController>(),
          )..start(),
          dispose: (_, provider) => provider.dispose(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => HealthProvider(HealthService())..restore(),
        ),
        ChangeNotifierProvider(
          create: (_) => DailyMetricsSelectionProvider()..restore(),
        ),
        ChangeNotifierProvider(
          create: (_) => PremiumAccessProvider(PremiumService())..start(),
        ),
        ChangeNotifierProvider(
          create: (_) => FoodPhotoProvider(FoodImageService())..start(),
        ),
        ChangeNotifierProvider(create: (_) => SafetyProvider()..start()),
        ChangeNotifierProvider(
          create: (context) => GuideController(
            GuideService(),
            context.read<PremiumAccessProvider>(),
          ),
        ),
        Provider(
          create: (_) => TrainingContentProvider(
            TrainingContentService(),
            WorkoutPlanService(WorkoutCatalogService()),
          )..start(),
          dispose: (_, provider) => provider.dispose(),
          lazy: false,
        ),
        Provider(
          create: (_) => HabitReminderProvider()..start(),
          dispose: (_, provider) => provider.dispose(),
          lazy: false,
        ),
        Provider(
          create: (_) =>
              BedtimeReminderProvider(HabitService().watchUserId())..start(),
          dispose: (_, provider) => provider.dispose(),
          lazy: false,
        ),
      ],
      child: Consumer<ThemeModeController>(
        builder: (context, controller, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(controller.mode),
          themeAnimationDuration: Duration.zero,
          navigatorKey: NavigationService.navigatorKey,
          initialRoute: AppRouter.splash,
          onGenerateRoute: AppRouterConfig.generateRoute,
          navigatorObservers: [
            FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance),
          ],
          builder: (context, child) => FlowModeTransitionHost(
            child: AppUpdateGate(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }
}
