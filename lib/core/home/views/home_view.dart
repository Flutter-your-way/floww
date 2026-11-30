import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme.dart';
import 'package:floww/config/theme/theme_controller.dart';
import 'package:floww/config/widgets/animations/app_collapsible_section.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/sheets/app_info_sheet.dart';
import 'package:floww/core/achievements/views/streak_achievements_sheet.dart';
import 'package:floww/core/auth/view_models/auth_view_model.dart';
import 'package:floww/core/flow_mode/widgets/flow_mode_debug_trigger.dart';
import 'package:floww/core/health/providers/health_provider.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/widgets/premium_gate.dart';
import 'package:floww/core/premium/widgets/premium_locked_card.dart';
import 'package:floww/core/home/models/home_view_data.dart';
import 'package:floww/core/guide/models/guide_step.dart';
import 'package:floww/core/guide/widgets/guide_replay_button.dart';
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
import 'package:floww/core/home/widgets/daily_metrics_card.dart';
import 'package:floww/core/home/widgets/daily_metrics_prompt_card.dart';
import 'package:floww/core/home/widgets/health_source_badge.dart';
import 'package:floww/core/home/widgets/flow_score_boost_card.dart';
import 'package:floww/core/home/widgets/flow_score_card.dart';
import 'package:floww/core/home/widgets/daily_quote_card.dart';
import 'package:floww/core/home/widgets/home_header.dart';
import 'package:floww/core/home/widgets/muscle_recovery_card.dart';
import 'package:floww/core/home/widgets/nutrition_summary_card.dart';
import 'package:floww/core/home/widgets/today_habit_card.dart';
import 'package:floww/core/home/widgets/today_progress_card.dart';
import 'package:floww/core/home/widgets/today_workout_card.dart';
import 'package:floww/core/home/widgets/wave_insight_banner.dart';
import 'package:floww/core/recovery/models/muscle_body_side.dart';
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
    NavigationService.instance.push(AppRouter.todaysWorkout);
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
    controller.select(switch (boost.kind) {
      FlowScoreBoostKind.workout => MainTabController.workoutTab,
      FlowScoreBoostKind.habits => MainTabController.habitsTab,
      FlowScoreBoostKind.nutrition => MainTabController.nutritionTab,
    });
  }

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

  void _openHealthBadge(HealthProvider health) {
    HapticManager.light();
    if (!health.isConnected) {
      health.connect();
      return;
    }
    if (health.canOpenSource) {
      health.openSource();
      return;
    }
    health.refresh();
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

        return AnimatedTheme(
          data: AppTheme.buildTheme(activeMode),
          duration: AppMotion.modeShift,
          curve: AppMotion.expandCurve,
          child: Builder(
            builder: (context) => Scaffold(
              body: AppBackground.list(
                safeAreaTop: false,
                mode: AppBackgroundMode.of(activeMode),
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  SizedBox(
                    height: MediaQuery.paddingOf(context).top + AppSpacing.lg,
                  ),
                  HomeHeader(
                    greeting: home.greeting,
                    userName: home.userName,
                    streakCount: home.streakCount,
                    avatarUrl: context.watch<AuthViewModel>().avatarUrl,
                    avatarInitial: context.watch<AuthViewModel>().avatarInitial,
                    onAvatarTap: _openProfile,
                    onStreakTap: () => _openStreak(context, home),
                    action: const GuideReplayButton(),
                    accessory: GuideTarget(
                      id: GuideTargetId.homeHealth,
                      child: HealthSourceBadge(
                        iconAsset: health.sourceIcon,
                        connected: health.isConnected,
                        semanticLabel: health.badgeLabel,
                        onTap: () => _openHealthBadge(health),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl2),
                  GuideTarget(
                    id: GuideTargetId.homeFlowScore,
                    child: FlowModeDebugTrigger(
                      child: FlowScoreCard(
                        percent: home.displayFlowScorePercent,
                        recoveryLevel: home.recoveryLevel,
                        hasRecoveryData: home.hasRecoveryData,
                        recoveryMetrics: home.recoveryDetail.displayMetrics,
                        todayMode: activeMode,
                        onStartWorkout: () => _startWorkout(context, home),
                        onBreakdownTap: () => _openBreakdown(context, home),
                        onRecoveryTap: () => _openRecovery(context, home),
                        onModeTap: () => _openFlowMode(context, home, flowMode),
                      ),
                    ),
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
                      onStartWorkout: () => _startWorkout(context, home),
                      onViewSummary: () =>
                          _openWorkoutSummary(home.completedWorkout),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  GuideTarget(
                    id: GuideTargetId.homeHabits,
                    child: TodayHabitCard(
                      habits: home.habits,
                      onCreateFirstHabit: () => _createFirstHabit(context),
                      onTap: () => _openHabits(context),
                      onToggleHabit: (habit) => _toggleHabit(context, habit),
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
                    visible: !home.hasActivityToday,
                    gap: AppSpacing.lg,
                    child: FlowScoreBoostCard(
                      boosts: home.flowScoreBoosts,
                      onBoostTap: (boost) => _openBoost(context, boost),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  if (health.hasAllPermissions || metrics.hasData)
                    DailyMetricsCard(
                      data: metrics,
                      onInfoTap: () => _openMetricsInfo(context, metrics),
                      onCustomizeTap: () => _openMetricsPicker(context),
                      onMetricTap: _openMetric,
                      onBodyCompositionTap: () =>
                          _openBodyComposition(context, health),
                    )
                  else
                    DailyMetricsPromptCard(
                      data: metrics,
                      onAllow: _openHealthPermissions,
                    ),
                  SizedBox(height: AppSpacing.lg),
                  TodayProgressCard(progress: home.todayProgress),
                  SizedBox(height: AppSpacing.lg),
                  MuscleRecoveryCard(
                    data: home.muscleRecovery,
                    frontTemplate: home.muscleMapOf(MuscleBodySide.front),
                    backTemplate: home.muscleMapOf(MuscleBodySide.back),
                    onTap: () => NavigationService.instance.push(
                      AppRouter.muscleRecovery,
                    ),
                  ),
                  if (home.waveInsight != null) ...[
                    SizedBox(height: AppSpacing.lg),
                    PremiumGate(
                      capability: PremiumCapability.personalizedRecommendations,
                      placeholder: const SizedBox.shrink(),
                      locked: const PremiumLockedCard(
                        capability:
                            PremiumCapability.personalizedRecommendations,
                      ),
                      child: WaveInsightBanner(message: home.waveInsight!),
                    ),
                  ],
                  SizedBox(
                    height:
                        MediaQuery.viewPaddingOf(context).bottom + AppSizes.s96,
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
