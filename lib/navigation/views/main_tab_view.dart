import 'package:floww/config/utils/backgrounds/app_background_ambient.dart';
import 'package:floww/config/constants/app_images.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/images/image_precacher.dart';
import 'package:floww/core/achievements/services/achievements_service.dart';
import 'package:floww/core/flow_mode/providers/flow_mode_controller.dart';
import 'package:floww/core/flow_mode/widgets/flow_mode_ambient_layer.dart';
import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/core/guide/providers/guide_controller.dart';
import 'package:floww/core/guide/widgets/guide_overlay.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/health/services/health_log_service.dart';
import 'package:floww/core/home/providers/home_provider.dart';
import 'package:floww/core/home/services/home_service.dart';
import 'package:floww/core/home/services/home_snapshot_builder.dart';
import 'package:floww/core/profile/services/profile_service.dart';
import 'package:floww/core/wave/views/wave_chat_sheet.dart';
import 'package:floww/core/workout/services/workout_catalog_service.dart';
import 'package:floww/core/workout/services/workout_plan_generator_service.dart';
import 'package:floww/core/workout/services/workout_plan_service.dart';
import 'package:floww/core/workout/services/workout_program_service.dart';
import 'package:floww/core/workout/services/workout_session_service.dart';
import 'package:floww/core/workout/models/workout_tab.dart';
import 'package:floww/core/workout/view_models/workout_view_model.dart';
import 'package:floww/core/workout/view_models/exercise_library_view_model.dart';
import 'package:floww/core/workout/views/workout_view.dart';
import 'package:floww/core/home/views/home_view.dart';
import 'package:floww/core/nutrition/services/diet_plan_service.dart';
import 'package:floww/core/nutrition/services/nutrition_goal_service.dart';
import 'package:floww/core/nutrition/services/nutrition_log_service.dart';
import 'package:floww/core/nutrition/view_models/nutrition_view_model.dart';
import 'package:floww/core/nutrition/views/nutrition_view.dart';
import 'package:floww/core/habits/services/habit_service.dart';
import 'package:floww/core/habits/services/habit_source_sync.dart';
import 'package:floww/core/habits/view_models/habits_view_model.dart';
import 'package:floww/core/habits/views/habits_view.dart';
import 'package:floww/core/progress/services/progress_service.dart';
import 'package:floww/core/progress/services/strength_service.dart';
import 'package:floww/core/progress/view_models/strength_level_view_model.dart';
import 'package:floww/core/progress/view_models/progress_view_model.dart';
import 'package:floww/core/progress/views/progress_view.dart';
import 'package:floww/navigation/view_models/main_tab_controller.dart';
import 'package:floww/navigation/widgets/app_bottom_nav_bar.dart';
import 'package:floww/navigation/widgets/lazy_tab_stack.dart';
import 'package:floww/navigation/widgets/wave_orb_button.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainTabView extends StatefulWidget {
  const MainTabView({super.key});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> {
  final MainTabController _controller = MainTabController();
  late final GuideController _guide;

  static const _tabSections = [
    GuideSection.home,
    GuideSection.nutrition,
    GuideSection.workout,
    GuideSection.habits,
    GuideSection.progress,
  ];

  static const _tabs = [
    NavTabItem(iconAsset: AppImages.tab_1, semanticLabel: 'Home'),
    NavTabItem(iconAsset: AppImages.tab_2, semanticLabel: 'Nutrition'),
    NavTabItem(iconAsset: AppImages.tab_3, semanticLabel: 'Activity'),
    NavTabItem(iconAsset: AppImages.tab_4, semanticLabel: 'Habits'),
    NavTabItem(iconAsset: AppImages.tab_5, semanticLabel: 'Progress'),
  ];

  static final _screens = [
    HomeView(),
    ChangeNotifierProvider(
      create: (context) => NutritionViewModel(
        NutritionLogService(),
        DietPlanService(NutritionLogService()),
        NutritionGoalService(),
      ),
      child: NutritionView(),
    ),
    _workoutTab(),
    ChangeNotifierProvider(
      create: (context) => HabitsViewModel(HabitService()),
      child: HabitsView(),
    ),
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => ProgressViewModel(ProgressService()),
        ),
        ChangeNotifierProvider(
          create: (context) => StrengthLevelViewModel(StrengthService()),
        ),
      ],
      child: ProgressView(),
    ),
  ];

  static HomeProvider _createHomeProvider(
    FlowModeController flowModeController,
  ) {
    final nutritionLogService = NutritionLogService();
    final sessionService = WorkoutSessionService();
    final progressService = ProgressService(
      nutritionLogService: nutritionLogService,
    );
    final achievementsService = AchievementsService(
      progressService: progressService,
      sessionService: sessionService,
      nutritionLogService: nutritionLogService,
    );

    return HomeProvider(
      HomeService(
        ProfileService(),
        HabitService(),
        nutritionLogService,
        WorkoutPlanService(WorkoutCatalogService()),
        sessionService,
        HealthLogService(),
        progressService,
      ),
      HomeSnapshotBuilder(),
      achievementsService,
      flowModeController,
    );
  }

  static Widget _workoutTab() {
    final catalogService = WorkoutCatalogService();
    final sessionService = WorkoutSessionService();
    return MultiProvider(
      providers: [
        ChangeNotifierProxyProvider<MainTabController, WorkoutViewModel>(
          create: (context) => WorkoutViewModel(
            sessionService,
            WorkoutPlanService(catalogService),
            WorkoutProgramService(),
            catalogService,
            WorkoutPlanGeneratorService(),
          ),
          update: (context, controller, viewModel) {
            if (controller.shouldOpenPrograms) {
              controller.consumeOpenPrograms();
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => viewModel?.selectTab(WorkoutTab.programs),
              );
            }
            return viewModel!;
          },
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ExerciseLibraryViewModel(catalogService, sessionService),
        ),
      ],
      child: WorkoutView(),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onTabChanged);
    _guide.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _guide = context.read<GuideController>();
    _controller.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HealthProvider>().refresh();
      _guide.start(_tabSections[_controller.index]);
    });
  }

  void _onTabChanged() => _guide.visit(_tabSections[_controller.index]);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false,
          create: (context) =>
              _createHomeProvider(context.read<FlowModeController>()),
        ),
        Provider(
          lazy: false,
          create: (context) =>
              HabitSourceSync(context.read<HealthProvider>())..start(),
          dispose: (context, HabitSourceSync sync) => sync.dispose(),
        ),
      ],
      child: ImagePrecacher(
        urls: AppImages.remotePhotos,
        thumbnailsOnly: true,
        child: ChangeNotifierProvider.value(
          value: _controller,
          child: Consumer<MainTabController>(
            builder: (context, controller, child) =>
                _buildScaffold(context, controller),
          ),
        ),
      ),
    );
  }

  void _openWave(BuildContext context) {
    HapticManager.light();
    showWaveChatSheet(context);
  }

  Widget _buildScaffold(BuildContext context, MainTabController controller) {
    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: Stack(
        children: [
          Positioned.fill(
            child: AppBackgroundAmbient(
              layer: const FlowModeAmbientLayer(),
              child: const bool.fromEnvironment('PERF_OFF_TABS')
                  ? const SizedBox.expand()
                  : LazyTabStack(index: controller.index, children: _screens),
            ),
          ),
          Positioned(
            left: AppBottomNavBar.sideInset,
            right: AppBottomNavBar.sideInset,
            bottom: AppBottomNavBar.bottomInsetOf(context),
            child: AppBottomNavBar(
              items: _tabs,
              selectedIndex: controller.index,
              onTabSelected: controller.select,
              trailing: WaveOrbButton(onTap: () => _openWave(context)),
              onTrailingSelected: () => _openWave(context),
            ),
          ),
          if (!const bool.fromEnvironment('PERF_OFF_GUIDE'))
            Positioned.fill(child: const GuideOverlay()),
        ],
      ),
    );
  }
}

class NavTabItem {
  const NavTabItem({required this.iconAsset, required this.semanticLabel});

  final String iconAsset;
  final String semanticLabel;
}
