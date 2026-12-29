import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/core/achievements/views/streak_achievements_sheet.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/widgets/flow_mode_debug_trigger.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/widgets/premium_gate.dart';
import 'package:floww/core/premium/widgets/premium_locked_card.dart';
import 'package:floww/core/flow_score/views/flow_check_in_sheet.dart';
import 'package:floww/core/home/models/home_body_view_data.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/core/guide/widgets/guide_target.dart';
import 'package:floww/core/home/providers/home_provider.dart';
import 'package:floww/core/home/views/flow_mode_sheet.dart';
import 'package:floww/core/home/views/flow_score_breakdown_sheet.dart';
import 'package:floww/core/home/views/body_composition_sheet.dart';
import 'package:floww/core/home/views/daily_metrics_picker_sheet.dart';
import 'package:floww/core/home/models/daily_metrics_view_data.dart';
import 'package:floww/core/home/providers/daily_metrics_selection_provider.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';
import 'package:floww/core/home/views/recovery_sheet.dart';
import 'package:floww/core/home/services/daily_metrics_presenter.dart';
import 'package:floww/core/home/services/home_body_presenter.dart';
import 'package:floww/core/home/widgets/daily_metrics_card.dart';
import 'package:floww/core/home/widgets/daily_metrics_prompt_card.dart';
import 'package:floww/core/home/widgets/flow_score_boost_card.dart';
import 'package:floww/core/home/widgets/body_hero/home_body_hero.dart';
import 'package:floww/core/home/widgets/body_hero/home_opening.dart';
import 'package:floww/core/home/widgets/daily_quote_card.dart';
import 'package:floww/core/home/widgets/home_header.dart';
import 'package:floww/core/home/widgets/nutrition_summary_card.dart';
import 'package:floww/core/home/widgets/today_habit_card.dart';
import 'package:floww/core/home/widgets/today_progress_card.dart';
import 'package:floww/core/home/widgets/today_workout_card.dart';
import 'package:floww/core/home/widgets/wave_insight_banner.dart';
import 'package:floww/core/safety/widgets/answers_catch_up_card.dart';
import 'package:floww/core/safety/widgets/health_check_card.dart';
import 'package:floww/core/safety/widgets/safety_lock_card.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/view_models/main_tab_controller.dart';
import 'package:floww/navigation/services/navigation_service.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  void _openProfile() {
    HapticManager.light();
    NavigationService.instance.push(AppRouter.profile);
  }

  void _startWorkout(BuildContext context, HomeProvider home) {
    HapticManager.light();
    final resumeArgs = home.resumeArgs;
    if (resumeArgs != null) {
      NavigationService.instance.push(
        AppRouter.activeWorkout,
        arguments: resumeArgs,
      );
      return;
    }
    final controller = context.read<MainTabController?>();
    if (home.workout == null && controller != null) {
      controller.select(MainTabController.workoutTab);
      return;
    }
    NavigationService.instance.push(
      AppRouter.todaysWorkout,
      arguments: home.startArgs,
    );
  }

  void _openPrograms(BuildContext context) {
    HapticManager.light();
    context.read<MainTabController?>()?.openPrograms();
  }

  void _openWorkoutSummary(CompletedWorkout? completed) {
    if (completed == null) return;
    HapticManager.light();
    NavigationService.instance.push(
      AppRouter.workoutDetails,
      arguments: completed.sessionId,
    );
  }

  void _openHabits(BuildContext context) {
    HapticManager.light();
    final controller = context.read<MainTabController?>();
    if (controller == null) {
      NavigationService.instance.push(AppRouter.habitCalendar);
      return;
    }
    controller.select(MainTabController.habitsTab);
  }

  void _openBoost(BuildContext context, FlowScoreBoost boost) {
    HapticManager.light();
    final controller = context.read<MainTabController?>();
    if (controller == null) return;
    if (boost.kind == FlowScoreBoostKind.checkIn) {
      _openCheckIn(context, context.read<HomeProvider>());
      return;
    }
    controller.select(switch (boost.kind) {
      FlowScoreBoostKind.workout => MainTabController.workoutTab,
      FlowScoreBoostKind.habits ||
      FlowScoreBoostKind.sleep => MainTabController.habitsTab,
      FlowScoreBoostKind.nutrition ||
      FlowScoreBoostKind.water ||
      FlowScoreBoostKind.checkIn => MainTabController.nutritionTab,
    });
  }

  void _openCheckIn(BuildContext context, HomeProvider home) {
    HapticManager.light();
    FlowCheckInSheet.show(
      context,
      hasWearable: home.hasWearableToday,
      initial: home.todayCheckIn,
      onSave: home.saveCheckIn,
    );
  }

  VoidCallback? _captionActionOf(BuildContext context, HomeProvider home) =>
      switch (home.flowCaptionAction) {
        FlowCaptionAction.checkIn => () => _openCheckIn(context, home),
        FlowCaptionAction.logMeals =>
          () => context.read<MainTabController?>()?.select(
            MainTabController.nutritionTab,
          ),
        FlowCaptionAction.none => null,
      };

  void _toggleHabit(BuildContext context, HabitItem habit) {
    HapticManager.selection();
    context.read<HomeProvider>().toggleHabit(habit.id);
  }

  void _createFirstHabit(BuildContext context) {
    HapticManager.light();
    final controller = context.read<MainTabController?>();
    if (controller == null) {
      NavigationService.instance.push(AppRouter.habitCalendar);
      return;
    }
    controller.openHabitCreation();
  }

  void _openNutrition(BuildContext context) {
    HapticManager.light();
    context.read<MainTabController?>()?.select(MainTabController.nutritionTab);
  }

  void _openBreakdown(BuildContext context, HomeProvider home) {
    HapticManager.light();
    FlowScoreBreakdownSheet.show(context, breakdown: home.flowScoreBreakdown);
  }

  void _openFlowMode(
    BuildContext context,
    HomeProvider home,
    FlowModeDetail detail,
  ) {
    HapticManager.light();
    FlowModeSheet.show(
      context,
      detail: detail,
      onStartWorkout: () {
        NavigationService.instance.pop();
        _startWorkout(context, home);
      },
    );
  }

  void _openRecovery(BuildContext context, HomeProvider home) {
    HapticManager.light();
    RecoverySheet.show(context, detail: home.recoveryDetail);
  }

  void _openMuscleRecovery() {
    NavigationService.instance.push(AppRouter.muscleRecovery);
  }

  void _openHealthPermissions() {
    HapticManager.light();
    NavigationService.instance.push(
      AppRouter.connectWearables,
      arguments: true,
    );
  }

  void _openMetricsInfo(BuildContext context, DailyMetricsViewData metrics) {
    HapticManager.light();
    AppInfoSheet.show(
      context,
      title: metrics.infoTitle,
      message: metrics.infoMessage,
      icon: AppIcons.flowScore,
    );
  }

  void _openMetricsPicker(BuildContext context) {
    HapticManager.light();
    DailyMetricsPickerSheet.show(context);
  }

  void _openMetric(HealthMetricKind kind) {
    HapticManager.light();
    NavigationService.instance.push(
      AppRouter.healthMetricDetail,
      arguments: kind,
    );
  }

  void _openPin(BuildContext context, HomeProvider home, HomeBodyPin pin) {
    final kind = switch (pin) {
      HomeBodyPin.sleep => HealthMetricKind.sleep,
      HomeBodyPin.hrv => HealthMetricKind.hrv,
      HomeBodyPin.steps => HealthMetricKind.steps,
      HomeBodyPin.calories || HomeBodyPin.recovery => null,
    };
    if (kind != null) return _openMetric(kind);
    return pin == HomeBodyPin.recovery
        ? _openRecovery(context, home)
        : _openNutrition(context);
  }

  void _openBodyComposition(BuildContext context, HealthProvider health) {
    HapticManager.light();
    BodyCompositionSheet.show(
      context,
      data: DailyMetricsPresenter.bodyCompositionOf(
        health.vitals,
        source: health.sourceName,
      ),
      onMetricTap: (kind) {
        NavigationService.instance.pop();
        _openMetric(kind);
      },
    );
  }

  void _openStreak(BuildContext context, HomeProvider home) {
    HapticManager.light();
    StreakAchievementsSheet.show(context, summary: home.streakSummary);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<HomeProvider, HealthProvider>(
      builder: (context, home, health, child) {
        final flowMode = home.flowModeDetail;
        final metrics = DailyMetricsPresenter.of(
          health.vitals,
          source: health.sourceName,
          selection: context.watch<DailyMetricsSelectionProvider>(),
        );
        final activeMode = context.watch<ThemeModeController>().mode;

        return Theme(
          data: AppTheme.buildTheme(activeMode),
          child: Builder(
            builder: (context) => Scaffold(
              body: !home.isReady
                  ? AppBackground(
                      mode: AppBackgroundMode.of(activeMode),
                      child: const Center(child: AppSectionLoader()),
                    )
                  : AppBackground.list(
                      safeAreaTop: false,
                      mode: AppBackgroundMode.of(activeMode),
                      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                      children: const bool.fromEnvironment('PERF_OFF_HOMEBODY')
                          ? const []
                          : [
                              HomeOpening(
                                children: [
                                  SizedBox(
                                    height:
                                        MediaQuery.paddingOf(context).top +
                                        AppSpacing.lg,
                                  ),
                                  HomeHeader(
                                    greeting: home.greeting,
                                    userName: home.userName,
                                    streakCount: home.streakCount,
                                    avatarUrl: context
                                        .watch<AuthViewModel>()
                                        .avatarUrl,
                                    avatarInitial: context
                                        .watch<AuthViewModel>()
                                        .avatarInitial,
                                    onAvatarTap: _openProfile,
                                    onStreakTap: () =>
                                        _openStreak(context, home),
                                  ),
                                  SizedBox(height: AppSpacing.xl3),
                                  const SafetyLockCard(
                                    bottomGap: AppSpacing.lg,
                                  ),
                                  const HealthCheckCard(
                                    bottomGap: AppSpacing.lg,
                                  ),
                                  const AnswersCatchUpCard(
                                    bottomGap: AppSpacing.lg,
                                  ),
                                  FlowModeDebugTrigger(
                                    child: HomeBodyHero(
                                      percent: home.displayFlowScorePercent,
                                      isEmpty:
                                          !home.hasFlowScore &&
                                          !home.showsStartingPoint,
                                      mode: activeMode,
                                      mesh: home.muscleMap,
                                      statuses: home.muscleRecovery.statuses,
                                      pins: HomeBodyPresenter.pinsOf(
                                        health.vitals,
                                        caloriesEaten:
                                            home.nutrition.totalCalories,
                                        recoveryLevel: home.recoveryLevel,
                                        hasRecoveryData: home.hasRecoveryData,
                                      ),
                                      needsCheckIn:
                                          home.flowCaptionAction ==
                                          FlowCaptionAction.checkIn,
                                      caption: home.flowCaption,
                                      onCaptionTap: _captionActionOf(
                                        context,
                                        home,
                                      ),
                                      onCheckIn: () =>
                                          _openCheckIn(context, home),
                                      onScoreTap: () =>
                                          _openBreakdown(context, home),
                                      onModeTap: () => _openFlowMode(
                                        context,
                                        home,
                                        flowMode,
                                      ),
                                      onBodyTap: _openMuscleRecovery,
                                      onPinTap: (pin) =>
                                          _openPin(context, home, pin),
                                    ),
                                  ),
                                ],
                              ),
                              AppCollapsibleSection(
                                visible: home.dailyQuote != null,
                                gap: AppSpacing.lg,
                                animateIn: true,
                                child: home.dailyQuote == null
                                    ? const SizedBox.shrink()
                                    : DailyQuoteCard(quote: home.dailyQuote!),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              GuideTarget(
                                id: GuideTargetId.homeWorkout,
                                child: TodayWorkoutCard(
                                  workout: home.workout,
                                  completed: home.completedWorkout,
                                  restDay: home.restDay,
                                  needsProgram: home.needsProgram,
                                  hasTrainedBefore: home.hasTrainedBefore,
                                  onOpenPrograms: () => _openPrograms(context),
                                  onStartWorkout: () =>
                                      _startWorkout(context, home),
                                  onViewSummary: () => _openWorkoutSummary(
                                    home.completedWorkout,
                                  ),
                                ),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              GuideTarget(
                                id: GuideTargetId.homeHabits,
                                child: TodayHabitCard(
                                  habits: home.habits,
                                  onCreateFirstHabit: () =>
                                      _createFirstHabit(context),
                                  onTap: () => _openHabits(context),
                                  onToggleHabit: (habit) =>
                                      _toggleHabit(context, habit),
                                ),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              GuideTarget(
                                id: GuideTargetId.homeNutrition,
                                child: NutritionSummaryCard(
                                  nutrition: home.nutrition,
                                  onTap: () => _openNutrition(context),
                                ),
                              ),
                              AppCollapsibleSection(
                                visible: home.flowScoreBoosts.isNotEmpty,
                                gap: AppSpacing.lg,
                                child: FlowScoreBoostCard(
                                  boosts: home.flowScoreBoosts,
                                  onBoostTap: (boost) =>
                                      _openBoost(context, boost),
                                ),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              GuideTarget(
                                id: GuideTargetId.homeMetrics,
                                child:
                                    health.hasAllPermissions || metrics.hasData
                                    ? DailyMetricsCard(
                                        data: metrics,
                                        onInfoTap: () =>
                                            _openMetricsInfo(context, metrics),
                                        onCustomizeTap: () =>
                                            _openMetricsPicker(context),
                                        onMetricTap: _openMetric,
                                        onBodyCompositionTap: () =>
                                            _openBodyComposition(
                                              context,
                                              health,
                                            ),
                                      )
                                    : DailyMetricsPromptCard(
                                        data: metrics,
                                        onAllow: _openHealthPermissions,
                                      ),
                              ),
                              SizedBox(height: AppSpacing.lg),
                              TodayProgressCard(progress: home.todayProgress),
                              if (home.waveInsight != null) ...[
                                SizedBox(height: AppSpacing.lg),
                                PremiumGate(
                                  capability: PremiumCapability
                                      .personalizedRecommendations,
                                  placeholder: const SizedBox.shrink(),
                                  locked: const PremiumLockedCard(
                                    capability: PremiumCapability
                                        .personalizedRecommendations,
                                  ),
                                  child: WaveInsightBanner(
                                    message: home.waveInsight!,
                                  ),
                                ),
                              ],
                              SizedBox(
                                height:
                                    MediaQuery.viewPaddingOf(context).bottom +
                                    AppSizes.s96,
                              ),
                            ],
                    ),
            ),
          ),
        );
      },
    );
  }
}
