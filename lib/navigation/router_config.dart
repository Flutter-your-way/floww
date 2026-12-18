import 'dart:typed_data';

import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/safety/widgets/safety_gate.dart';
import 'package:floww/core/gym/view_models/gym_placement_view_model.dart';
import 'package:floww/core/gym/views/gym_placement_view.dart';
import 'package:floww/core/calisthenics/services/calisthenics_pathways.dart';
import 'package:floww/core/calisthenics/view_models/calisthenics_hub_view_model.dart';
import 'package:floww/core/calisthenics/views/cal_skill_detail_view.dart';
import 'package:floww/core/calisthenics/views/calisthenics_hub_view.dart';
import 'package:floww/core/workout/models/active_workout_args.dart';
import 'package:floww/core/workout/models/todays_workout_args.dart';
import 'package:floww/core/workout/models/program_start_config.dart';
import 'package:floww/core/workout/view_models/program_editor_view_model.dart';
import 'package:floww/core/workout/views/program_editor_view.dart';
import 'package:floww/core/workout/models/program_list_args.dart';
import 'package:floww/core/workout/views/program_list_view.dart';

import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/achievements/view_models/achievements_view_model.dart';
import 'package:floww/core/achievements/views/achievements_view.dart';
import 'package:floww/core/auth/models/email_auth_mode.dart';
import 'package:floww/core/auth/services/auth_service.dart';
import 'package:floww/core/auth/views/splash_view.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/view_models/habit_calendar_view_model.dart';
import 'package:floww/core/habits/view_models/habit_details_view_model.dart';
import 'package:floww/core/habits/views/habit_calendar_view.dart';
import 'package:floww/core/habits/views/habit_details_view.dart';
import 'package:floww/core/nutrition/models/meal_details_args.dart';
import 'package:floww/core/nutrition/services/diet_plan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/services/food_camera_service.dart';
import 'package:floww/core/nutrition/services/food_scan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/services/photo_library_service.dart';
import 'package:floww/core/nutrition/view_models/diet_plan_view_model.dart';
import 'package:floww/core/nutrition/view_models/food_scan_view_model.dart';
import 'package:floww/core/nutrition/view_models/meal_details_view_model.dart';
import 'package:floww/core/nutrition/view_models/weekly_report_view_model.dart';
import 'package:floww/core/nutrition/view_models/food_log_history_view_model.dart';
import 'package:floww/core/nutrition/views/food_log_history_view.dart';
import 'package:floww/core/nutrition/views/diet_plan_view.dart';
import 'package:floww/core/nutrition/views/food_scan_view.dart';
import 'package:floww/core/nutrition/views/meal_details_view.dart';
import 'package:floww/core/nutrition/views/weekly_report_view.dart';
import 'package:floww/config/theme/app_mode.dart';
import 'package:floww/config/widgets/theme/forced_theme_mode.dart';
import 'package:floww/core/onboarding/providers/notification_permission_provider.dart';
import 'package:floww/core/onboarding/services/notification_permission_service.dart';
import 'package:floww/core/onboarding/views/connect_wearables_view.dart';
import 'package:floww/core/onboarding/views/notification_permission_view.dart';
import 'package:floww/core/profile/view_models/edit_daily_targets_view_model.dart';
import 'package:floww/core/profile/models/profile_edit_data.dart';
import 'package:floww/core/profile/view_models/edit_personal_info_view_model.dart';
import 'package:floww/core/profile/views/edit_daily_targets_view.dart';
import 'package:floww/core/profile/views/edit_personal_info_view.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/services/invoice_pdf_service.dart';
import 'package:floww/config/utils/share/share_service.dart';
import 'package:floww/core/premium/services/premium_service.dart';
import 'package:floww/core/premium/view_models/premium_upgrade_view_model.dart';
import 'package:floww/core/premium/view_models/premium_view_model.dart';
import 'package:floww/core/premium/views/premium_upgrade_view.dart';
import 'package:floww/core/premium/view_models/onboarding_paywall_view_model.dart';
import 'package:floww/core/premium/views/premium_invoices_view.dart';
import 'package:floww/core/premium/views/premium_view.dart';
import 'package:floww/core/premium/widgets/premium_gate.dart';
import 'package:floww/core/premium/widgets/premium_locked_page.dart';
import 'package:floww/core/profile/models/profile_photo_args.dart';
import 'package:floww/core/profile/services/profile_avatar_service.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/profile/view_models/profile_photo_crop_view_model.dart';
import 'package:floww/core/profile/views/profile_photo_crop_view.dart';
import 'package:floww/core/profile/views/profile_photo_view.dart';
import 'package:floww/core/recovery/services/muscle_map_service.dart';
import 'package:floww/core/recovery/services/muscle_recovery_service.dart';
import 'package:floww/core/recovery/view_models/muscle_recovery_view_model.dart';
import 'package:floww/core/recovery/views/muscle_recovery_view.dart';
import 'package:floww/core/profile/view_models/profile_view_model.dart';
import 'package:floww/core/profile/views/profile_view.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/health/view_models/health_metric_detail_view_model.dart';
import 'package:floww/core/health/views/health_metric_detail_view.dart';
import 'package:floww/core/settings/models/onboarding_answers_data.dart';
import 'package:floww/core/settings/services/onboarding_answers_service.dart';
import 'package:floww/core/settings/services/settings_service.dart';
import 'package:floww/core/progress/services/strength_service.dart';
import 'package:floww/core/progress/view_models/strength_level_view_model.dart';
import 'package:floww/core/progress/views/strength_level_view.dart';
import 'package:floww/core/progress/view_models/flow_score_report_view_model.dart';
import 'package:floww/core/progress/views/flow_score_report_view.dart';
import 'package:floww/core/progress/view_models/workout_volume_view_model.dart';
import 'package:floww/core/progress/views/workout_volume_view.dart';
import 'package:floww/core/settings/services/wearable_service.dart';
import 'package:floww/core/settings/view_models/connected_apps_view_model.dart';
import 'package:floww/core/settings/view_models/notification_settings_view_model.dart';
import 'package:floww/core/settings/view_models/onboarding_answer_edit_view_model.dart';
import 'package:floww/core/settings/view_models/onboarding_answers_view_model.dart';
import 'package:floww/core/settings/view_models/privacy_data_view_model.dart';
import 'package:floww/core/settings/view_models/units_view_model.dart';
import 'package:floww/core/settings/views/connected_apps_view.dart';
import 'package:floww/core/settings/views/notification_settings_view.dart';
import 'package:floww/core/settings/views/onboarding_answer_edit_view.dart';
import 'package:floww/core/settings/views/onboarding_answers_view.dart';
import 'package:floww/core/settings/views/privacy_data_view.dart';
import 'package:floww/core/settings/view_models/wave_memory_view_model.dart';
import 'package:floww/core/settings/views/wave_memory_view.dart';
import 'package:floww/core/wave/services/wave_memory_service.dart';
import 'package:floww/core/settings/views/units_view.dart';
import 'package:floww/core/workout/view_models/exercise_library_view_model.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_generator_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/yoga/services/yoga_course_service.dart';
import 'package:floww/core/yoga/view_models/yoga_class_view_model.dart';
import 'package:floww/core/yoga/view_models/yoga_course_view_model.dart';
import 'package:floww/core/yoga/views/yoga_course_view.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/workout/services/workout_alert_service.dart';
import 'package:floww/core/workout/services/workout_readiness_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/view_models/active_workout_view_model.dart';
import 'package:floww/core/workout/view_models/todays_workout_view_model.dart';
import 'package:floww/core/workout/view_models/workout_details_view_model.dart';
import 'package:floww/core/workout/views/active_workout_view.dart';
import 'package:floww/core/workout/views/todays_workout_view.dart';
import 'package:floww/core/workout/views/workout_details_view.dart';
import 'package:floww/core/onboarding/views/onboarding_question_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/auth/views/auth_view.dart';
import '../core/auth/views/email_sign_in_view.dart';
import '../core/auth/views/forgot_password_view.dart';
import '../core/auth/views/meet_waves_view.dart';
import 'app_router.dart';
import 'views/main_tab_view.dart';

class AppRouterConfig {
  AppRouterConfig._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRouter.splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: SplashView(),
          ),
        );
      case AppRouter.meetWaves:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: MeetWavesView(),
          ),
        );
      case AppRouter.emailSignIn:
        final mode =
            settings.arguments as EmailAuthMode? ?? EmailAuthMode.signIn;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: EmailSignInView(initialMode: mode),
          ),
        );
      case AppRouter.forgotPassword:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: ForgotPasswordView(),
          ),
        );
      case AppRouter.accountSetup:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              const ForcedThemeMode(mode: AppThemeMode.flow, child: AuthView()),
        );
      case AppRouter.onboardingQuestion:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: OnboardingQuestionView(),
          ),
        );
      case AppRouter.connectWearables:
        final fromApp = settings.arguments == true;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => fromApp
              ? const ConnectWearablesView(fromApp: true)
              : const ForcedThemeMode(
                  mode: AppThemeMode.flow,
                  child: ConnectWearablesView(),
                ),
        );
      case AppRouter.notificationPermission:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: ChangeNotifierProvider(
              create: (_) => NotificationPermissionProvider(
                NotificationPermissionService(AuthService()),
              ),
              child: const NotificationPermissionView(),
            ),
          ),
        );
      case AppRouter.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainTabView(),
        );
      case AppRouter.foodScan:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => FoodScanViewModel(
              FoodCameraService(),
              PhotoLibraryService(),
              FoodScanService(),
            )..startCamera(),
            child: const FoodScanView(),
          ),
        );
      case AppRouter.mealDetails:
        final args = settings.arguments! as MealDetailsArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => MealDetailsViewModel(
              NutritionLogService(),
              args.date,
              args.meal,
              NutritionGoalService(),
            ),
            child: const MealDetailsView(),
          ),
        );
      case AppRouter.weeklyNutritionReport:
        final date = settings.arguments as DateTime? ?? DateTime.now();
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PremiumGate(
            capability: PremiumCapability.advancedAnalytics,
            locked: const PremiumLockedPage(
              title: WeeklyReportView.pageTitle,
              capability: PremiumCapability.advancedAnalytics,
            ),
            child: ChangeNotifierProvider(
              create: (_) => WeeklyReportViewModel(
                NutritionLogService(),
                date,
                NutritionGoalService(),
              ),
              child: const WeeklyReportView(),
            ),
          ),
        );
      case AppRouter.foodLogHistory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => FoodLogHistoryViewModel(NutritionLogService()),
            child: const FoodLogHistoryView(),
          ),
        );
      case AppRouter.dietPlan:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PremiumGate(
            capability: PremiumCapability.personalizedRecommendations,
            locked: const PremiumLockedPage(
              title: DietPlanView.pageTitle,
              capability: PremiumCapability.personalizedRecommendations,
            ),
            child: ChangeNotifierProvider(
              create: (_) => DietPlanViewModel(
                DietPlanService(NutritionLogService()),
                NutritionGoalService(),
              ),
              child: const DietPlanView(),
            ),
          ),
        );
      case AppRouter.habitCalendar:
        final date = settings.arguments as DateTime? ?? DateTime.now();
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => HabitCalendarViewModel(HabitService(), date),
            child: const HabitCalendarView(),
          ),
        );
      case AppRouter.habitDetails:
        final habitId = settings.arguments! as String;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => HabitDetailsViewModel(HabitService(), habitId),
            child: const HabitDetailsView(),
          ),
        );
      case AppRouter.todaysWorkout:
        final arguments = settings.arguments;
        final todaysArgs = arguments is TodaysWorkoutArgs
            ? arguments
            : TodaysWorkoutArgs(date: arguments as DateTime? ?? DateTime.now());
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => TodaysWorkoutViewModel(
              WorkoutPlanService(WorkoutCatalogService()),
              WorkoutProgramService(),
              WorkoutSessionService(),
              WorkoutReadinessService(),
              context.read<PremiumAccessProvider>(),
              todaysArgs.date,
              catchUpFrom: todaysArgs.catchUpFrom,
            )..load(),
            child: const TodaysWorkoutView(),
          ),
        );
      case AppRouter.activeWorkout:
        final arguments = settings.arguments;
        final launch = arguments is ActiveWorkoutArgs
            ? arguments
            : ActiveWorkoutArgs(date: arguments as DateTime? ?? DateTime.now());
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => ActiveWorkoutViewModel(
              WorkoutSessionService(),
              WorkoutPlanService(WorkoutCatalogService()),
              WorkoutProgramService(),
              WorkoutCatalogService(),
              WorkoutReadinessService(),
              WorkoutAlertService(),
              context.read<PremiumAccessProvider>(),
              launch,
              modeController: context.read<FlowModeController>(),
            )..load(),
            child: ChangeNotifierProvider(
              create: (context) => YogaClassViewModel(
                context.read<ActiveWorkoutViewModel>(),
                YogaCourseService(),
              ),
              child: const SafetyGate(child: ActiveWorkoutView()),
            ),
          ),
        );
      case AppRouter.yogaCourse:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => YogaCourseViewModel(
              WorkoutProgramService(),
              WorkoutCatalogService(),
              YogaCourseService(),
            )..load(),
            child: const YogaCourseView(),
          ),
        );
      case AppRouter.calisthenicsHub:
        final hubArgs = settings.arguments is CalHubArgs
            ? settings.arguments as CalHubArgs
            : const CalHubArgs();
        return MaterialPageRoute<CalPathwayDecision>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => CalisthenicsHubViewModel(hubArgs),
            child: const CalisthenicsHubView(),
          ),
        );
      case AppRouter.gymPlacement:
        return MaterialPageRoute<GymPlacementOutcome>(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => GymPlacementViewModel()..load(),
            child: const GymPlacementView(),
          ),
        );
      case AppRouter.calisthenicsSkill:
        final skillArgs = settings.arguments as CalSkillArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) => CalisthenicsHubViewModel(
                  CalHubArgs(courseId: skillArgs.courseId),
                ),
              ),
              ChangeNotifierProvider(
                create: (_) => ExerciseLibraryViewModel(
                  WorkoutCatalogService(),
                  WorkoutSessionService(),
                ),
              ),
            ],
            child: CalSkillDetailView(skillId: skillArgs.skillId),
          ),
        );
      case AppRouter.programEditor:
        final args =
            settings.arguments as ProgramEditorArgs? ??
            const ProgramEditorArgs();
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ProgramEditorViewModel(
              WorkoutCatalogService(),
              WorkoutProgramService(),
              WorkoutPlanService(WorkoutCatalogService()),
              args,
            )..load(),
            child: const ProgramEditorView(),
          ),
        );
      case AppRouter.programList:
        final args = settings.arguments as ProgramListArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider.value(
            value: args.exerciseLibrary,
            child: ProgramListView(args: args),
          ),
        );
      case AppRouter.muscleRecovery:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => MuscleRecoveryViewModel(
              MuscleRecoveryService(),
              MuscleMapService(),
            ),
            child: const MuscleRecoveryView(),
          ),
        );
      case AppRouter.strengthLevel:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => StrengthLevelViewModel(StrengthService()),
            child: const StrengthLevelView(),
          ),
        );
      case AppRouter.healthMetricDetail:
        final kind = settings.arguments! as HealthMetricKind;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              ChangeNotifierProxyProvider<
                HealthProvider,
                HealthMetricDetailViewModel
              >(
                create: (context) {
                  final health = context.read<HealthProvider>();
                  return HealthMetricDetailViewModel(
                    kind: kind,
                    vitals: health.vitals,
                    sourceName: health.sourceName,
                  );
                },
                update: (_, health, viewModel) =>
                    viewModel!..updateVitals(health.vitals),
                child: const HealthMetricDetailView(),
              ),
        );
      case AppRouter.workoutVolume:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => WorkoutVolumeViewModel(WorkoutSessionService()),
            child: const WorkoutVolumeView(),
          ),
        );
      case AppRouter.flowScoreReport:
        final args = settings.arguments! as FlowScoreReportArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) =>
                FlowScoreReportViewModel(args.progress, period: args.period),
            child: const FlowScoreReportView(),
          ),
        );
      case AppRouter.achievements:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => AchievementsViewModel(AchievementsService()),
            child: const AchievementsView(),
          ),
        );
      case AppRouter.profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => ProfileViewModel(
              ProfileService(),
              AuthService(),
              context.read<PremiumAccessProvider>(),
            ),
            child: const ProfileView(),
          ),
        );
      case AppRouter.editProfile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => EditPersonalInfoViewModel(
              ProfileService(),
              ProfileAvatarService(),
              section: ProfileEditSection.profile,
            ),
            child: const EditPersonalInfoView(),
          ),
        );
      case AppRouter.editPersonalInfo:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => EditPersonalInfoViewModel(
              ProfileService(),
              ProfileAvatarService(),
            ),
            child: const EditPersonalInfoView(),
          ),
        );
      case AppRouter.profilePhotoCrop:
        final bytes = settings.arguments! as Uint8List;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ProfilePhotoCropViewModel(bytes),
            child: ProfilePhotoCropView(),
          ),
        );
      case AppRouter.profilePhoto:
        final args = settings.arguments! as ProfilePhotoArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ProfilePhotoView(args: args),
        );
      case AppRouter.editDailyTargets:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => EditDailyTargetsViewModel(ProfileService()),
            child: const EditDailyTargetsView(),
          ),
        );
      case AppRouter.connectedApps:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => ConnectedAppsViewModel(
              SettingsService(),
              WearableService(),
              context.read<HealthProvider>(),
            ),
            child: const ConnectedAppsView(),
          ),
        );
      case AppRouter.notificationSettings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => NotificationSettingsViewModel(SettingsService()),
            child: const NotificationSettingsView(),
          ),
        );
      case AppRouter.units:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => UnitsViewModel(SettingsService(), ProfileService()),
            child: const UnitsView(),
          ),
        );
      case AppRouter.onboardingAnswers:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => OnboardingAnswersViewModel(
              OnboardingAnswersService(),
              WorkoutPlanGeneratorService(),
              WorkoutProgramService(),
              WorkoutPlanService(WorkoutCatalogService()),
            ),
            child: const OnboardingAnswersView(),
          ),
        );
      case AppRouter.editOnboardingAnswer:
        final args = settings.arguments! as OnboardingAnswerEditArgs;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) =>
                OnboardingAnswerEditViewModel(OnboardingAnswersService(), args),
            child: const OnboardingAnswerEditView(),
          ),
        );
      case AppRouter.privacyData:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) =>
                PrivacyDataViewModel(SettingsService(), AuthService()),
            child: const PrivacyDataView(),
          ),
        );
      case AppRouter.waveMemory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => PremiumGate(
            capability: PremiumCapability.waveMemory,
            locked: const PremiumLockedPage(
              title: WaveMemoryViewModel.title,
              capability: PremiumCapability.waveMemory,
            ),
            child: ChangeNotifierProvider(
              create: (_) =>
                  WaveMemoryViewModel(WaveMemoryService(), SettingsService()),
              child: const WaveMemoryView(),
            ),
          ),
        );
      case AppRouter.premium:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => PremiumViewModel(
              PremiumService(),
              const InvoicePdfService(),
              const ShareService(),
              context.read<PremiumAccessProvider>(),
            ),
            child: const PremiumView(),
          ),
        );
      case AppRouter.premiumInvoices:
        final viewModel = settings.arguments! as PremiumViewModel;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider.value(
            value: viewModel,
            child: const PremiumInvoicesView(),
          ),
        );
      case AppRouter.premiumUpgrade:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (context) => PremiumUpgradeViewModel(
              PremiumService(),
              context.read<PremiumAccessProvider>(),
            ),
            child: const PremiumUpgradeView(),
          ),
        );
      case AppRouter.onboardingPaywall:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForcedThemeMode(
            mode: AppThemeMode.flow,
            child: ChangeNotifierProvider<PremiumUpgradeViewModel>(
              create: (context) => OnboardingPaywallViewModel(
                PremiumService(),
                context.read<PremiumAccessProvider>(),
              ),
              child: const PremiumUpgradeView(exitsToHome: true),
            ),
          ),
        );
      case AppRouter.workoutDetails:
        final workoutId = settings.arguments! as String;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) =>
                WorkoutDetailsViewModel(WorkoutSessionService(), workoutId),
            child: const WorkoutDetailsView(),
          ),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) =>
              const Scaffold(body: Center(child: Text("No View Found"))),
        );
    }
  }
}
