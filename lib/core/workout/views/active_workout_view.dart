import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/utils/backgrounds/app_background.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/app_card_swap.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/headers/custom_header.dart';
import 'package:floww/config/widgets/sheets/app_confirm_sheet.dart';
import 'package:floww/core/calisthenics/widgets/cal_set_rating_card.dart';
import 'package:floww/core/safety/views/stop_sign_flow.dart';
import 'package:floww/core/workout/models/active_workout_view_data.dart';
import 'package:floww/core/workout/view_models/active_workout_view_model.dart';
import 'package:floww/core/workout/views/active_exercise_options_sheet.dart';
import 'package:floww/core/workout/views/edit_set_sheet.dart';
import 'package:floww/core/workout/views/exercise_technique_sheet.dart';
import 'package:floww/core/workout/views/swap_exercise_sheet.dart';
import 'package:floww/core/workout/views/workout_completion_flow.dart';
import 'package:floww/core/workout/views/workout_queue_sheet.dart';
import 'package:floww/core/workout/widgets/active_exercise_hero_card.dart';
import 'package:floww/core/workout/widgets/active_set_card.dart';
import 'package:floww/core/workout/widgets/timer_adjust_row.dart';
import 'package:floww/core/workout/widgets/active_workout_action_bar.dart';
import 'package:floww/core/workout/widgets/active_workout_shell.dart';
import 'package:floww/core/workout/widgets/muscle_targets_card.dart';
import 'package:floww/core/workout/widgets/rest_timer_card.dart';
import 'package:floww/core/workout/widgets/set_input_card.dart';
import 'package:floww/core/workout/widgets/set_tracker.dart';
import 'package:floww/core/yoga/views/yoga_class_view.dart';
import 'package:floww/core/yoga/views/yoga_self_check_sheet.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class ActiveWorkoutView extends StatelessWidget {
  const ActiveWorkoutView({super.key});

  void _exit() {
    HapticManager.light();
    NavigationService.instance.pop();
  }

  Future<void> _confirmCancel(
    BuildContext context,
    ActiveWorkoutViewModel viewModel,
  ) async {
    HapticManager.light();
    final choice = await AppConfirmSheet.show(
      context,
      title: 'Cancel Workout?',
      message:
          'This discards the session and any sets you logged. Your plan for '
          'today stays, so you can start it again later.',
      confirmLabel: 'Cancel Workout',
      alternateLabel: 'Keep Going',
      icon: AppIcons.stop,
      isDestructive: true,
    );
    if (choice != AppConfirmChoice.confirm) return;
    HapticManager.medium();
    if (await viewModel.cancel()) NavigationService.instance.pop();
  }

  Future<void> _reportUnwell(
    BuildContext context,
    ActiveWorkoutViewModel viewModel,
  ) async {
    final ended = await StopSignFlow.run(
      context,
      endSession: () async {
        await viewModel.cancel();
      },
    );
    if (ended) NavigationService.instance.pop();
  }

  Future<void> _openOptions(
    BuildContext context,
    ActiveWorkoutViewModel viewModel,
  ) async {
    HapticManager.light();
    final action = await ActiveExerciseOptionsSheet.show(context, viewModel);
    if (action == null || !context.mounted) return;
    switch (action) {
      case ActiveOptionAction.technique:
        await ExerciseTechniqueSheet.show(context, viewModel);
      case ActiveOptionAction.undoLastSet:
        viewModel.undoLastSet();
      case ActiveOptionAction.addSet:
        viewModel.addSet();
      case ActiveOptionAction.removeSet:
        viewModel.removeSet();
      case ActiveOptionAction.swapExercise:
        await SwapExerciseSheet.show(context, viewModel);
      case ActiveOptionAction.superset:
        viewModel.toggleSuperset();
      case ActiveOptionAction.reorder:
        await WorkoutQueueSheet.show(context, viewModel);
      case ActiveOptionAction.finishEarly:
        await _confirmFinish(context, viewModel);
    }
  }

  Future<void> _confirmFinish(
    BuildContext context,
    ActiveWorkoutViewModel viewModel,
  ) async {
    final choice = await AppConfirmSheet.show(
      context,
      title: 'Finish Workout?',
      message:
          'WAVE will save the sets you logged and mark the rest of this '
          'session as not done.',
      confirmLabel: 'Finish Now',
      alternateLabel: 'Keep Going',
      icon: AppIcons.goal,
    );
    if (choice != AppConfirmChoice.confirm) return;
    HapticManager.success();
    await viewModel.finishEarly();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ActiveWorkoutViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.shouldStartCompletion) {
          viewModel.markCompletionStarted();
          final completionViewModel = viewModel.completionViewModel();
          if (completionViewModel != null) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => WorkoutCompletionFlow.start(
                context: context,
                viewModel: completionViewModel,
                checkIn: viewModel.isYogaClass ? YogaSelfCheckSheet.show : null,
              ),
            );
          }
        }
        final session = viewModel.session;
        if (session == null) {
          return _ActiveWorkoutPlaceholder(
            isLoading: viewModel.isLoading,
            errorMessage: viewModel.errorMessage,
            onRetry: viewModel.load,
            onExit: _exit,
          );
        }

        if (viewModel.isYogaClass) {
          return YogaClassView(
            onExit: _exit,
            onCancel: () => _confirmCancel(context, viewModel),
            onFinishEarly: () => _confirmFinish(context, viewModel),
            onUnwell: () => _reportUnwell(context, viewModel),
          );
        }

        return ActiveWorkoutShell(
          imageUrls: viewModel.imageUrls,
          alertEvents: viewModel.restEnded,
          onExit: _exit,
          onClose: () => _confirmCancel(context, viewModel),
          onUnwell: () => _reportUnwell(context, viewModel),
          progress: session.progress,
          exerciseLabel: session.exerciseLabel,
          setLabel: session.setLabel,
          showsFinishOverlay: viewModel.showsFinishOverlay,
          isFinished: viewModel.isFinished,
          finishSummary: viewModel.finishSummary,
          actionBar: ActiveWorkoutActionBar(
            label: session.primaryActionLabel,
            isResting: session.isResting,
            isPaused: session.isPaused,
            onPrimary: () {
              HapticManager.medium();
              viewModel.primaryAction();
            },
            onTogglePause: () {
              HapticManager.light();
              viewModel.togglePause();
            },
            onSkip: () {
              HapticManager.light();
              viewModel.skipExercise();
            },
          ),
          children: [
            AppCardSwap(
              child: session.isResting
                  ? Column(
                      key: const ValueKey(_ContentKey.rest),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SetTracker(sets: session.exercise.setDots),
                        SizedBox(height: AppSpacing.xl2),
                        RestTimerCard(
                          title: viewModel.restTitle,
                          secondsLabel: session.restSecondsLabel,
                          nextUpLabel: session.nextUpLabel,
                          canShorten: session.canShortenRest,
                          onSkip: viewModel.skipRest,
                          onAdjust: (steps) {
                            HapticManager.selection();
                            viewModel.adjustRest(steps);
                          },
                        ),
                        if (viewModel.restNudge case final nudge?) ...[
                          SizedBox(height: AppSpacing.xl),
                          TipCard(title: nudge, icon: AppIcons.timer),
                        ],
                        if (viewModel.canRateLastSet) ...[
                          SizedBox(height: AppSpacing.xl),
                          CalSetRatingCard(
                            form: viewModel.lastSetForm,
                            pain: viewModel.lastSetPain,
                            maxPain: ActiveWorkoutViewModel.maxPain,
                            onForm: (form) {
                              HapticManager.selection();
                              viewModel.rateLastSet(form: form);
                            },
                            onPain: (pain) => viewModel.rateLastSet(pain: pain),
                          ),
                        ],
                      ],
                    )
                  : _ExerciseContent(
                      key: const ValueKey(_ContentKey.exercise),
                      exercise: session.exercise,
                      session: session,
                      viewModel: viewModel,
                      onOptions: () => _openOptions(context, viewModel),
                      onEditSet: (index) {
                        HapticManager.light();
                        EditSetSheet.show(context, viewModel, index);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

enum _ContentKey { rest, exercise, timer, set, hero, input, none }

class _ExerciseContent extends StatelessWidget {
  const _ExerciseContent({
    super.key,
    required this.exercise,
    required this.session,
    required this.viewModel,
    required this.onOptions,
    required this.onEditSet,
  });

  final ActiveExerciseItem exercise;
  final ActiveWorkoutItem session;
  final ActiveWorkoutViewModel viewModel;
  final VoidCallback onOptions;
  final ValueChanged<int> onEditSet;

  @override
  Widget build(BuildContext context) {
    final input = exercise.input;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCardSwap(
          child: session.isTiming
              ? ActiveSetCard(
                  key: const ValueKey(_ContentKey.timer),
                  name: exercise.name,
                  metricValue: exercise.targetValue,
                  metricDetail: exercise.targetLabel,
                  statusLabel: session.setLabel,
                  clockLabel: session.workClockLabel,
                  clockCaption: 'time left',
                  progress: session.workProgress,
                  isPaused: session.isPaused,
                  imageUrl: exercise.imageUrl,
                  video: exercise.video,
                  isVideoLoading: exercise.isVideoLoading,
                  onAction: onOptions,
                  footer: TimerAdjustRow(
                    label: session.workAdjustLabel,
                    canShorten: session.canShortenWork,
                    onAdjust: (steps) {
                      HapticManager.selection();
                      viewModel.adjustWork(steps);
                    },
                  ),
                )
              : session.isSetActive
              ? ActiveSetCard(
                  key: const ValueKey(_ContentKey.set),
                  name: exercise.name,
                  metricValue: exercise.targetValue,
                  metricDetail: exercise.targetLabel,
                  statusLabel: session.setLabel,
                  clockLabel: session.setClockLabel,
                  clockCaption: 'time in set',
                  isPaused: session.isPaused,
                  imageUrl: exercise.imageUrl,
                  video: exercise.video,
                  isVideoLoading: exercise.isVideoLoading,
                  onAction: onOptions,
                )
              : ActiveExerciseHeroCard(
                  key: ValueKey((_ContentKey.hero, exercise.name)),
                  exercise: exercise,
                  onOptions: onOptions,
                ),
        ),
        SizedBox(height: AppSpacing.xl2),
        SetTracker(sets: exercise.setDots, onTapLogged: onEditSet),
        AppCardSwap(
          child: session.isTiming
              ? const SizedBox.shrink(key: ValueKey(_ContentKey.none))
              : Column(
                  key: const ValueKey(_ContentKey.input),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!session.isSetActive) ...[
                      SizedBox(height: AppSpacing.xl2),
                      SetInputCard(
                        primary: input.primary,
                        weight: input.weight,
                        reserve: input.reserve,
                        onAdjustPrimary: viewModel.adjustPrimary,
                        onAdjustWeight: viewModel.adjustWeight,
                        onAdjustReserve: viewModel.adjustReserve,
                      ),
                    ],
                    if (!exercise.muscles.targets.isEmpty) ...[
                      SizedBox(height: AppSpacing.lg),
                      MuscleTargetsCard(
                        item: exercise.muscles,
                        mesh: viewModel.muscleMap,
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _ActiveWorkoutPlaceholder extends StatelessWidget {
  const _ActiveWorkoutPlaceholder({
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    required this.onExit,
  });

  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRetry;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = context.sizes.screenHorizontalPadding;
    final message = errorMessage;

    return Scaffold(
      backgroundColor: context.colors.backgroundPrimary,
      body: AppBackground(
        mode: AppBackgroundMode.active(context),
        isInner: true,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomHeader(onBackPressed: onExit, onClosePressed: onExit),
              if (isLoading)
                const AppSectionLoader()
              else if (message != null)
                AppErrorCard(message: message, onRetry: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
