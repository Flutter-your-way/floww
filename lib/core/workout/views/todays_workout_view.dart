import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/images/image_precacher.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/gym/view_models/gym_placement_view_model.dart';
import 'package:floww/core/premium/providers/premium_access_provider.dart';
import 'package:floww/core/premium/widgets/premium_gate.dart';
import 'package:floww/core/premium/widgets/premium_locked_card.dart';
import 'package:floww/core/workout/view_models/todays_workout_view_model.dart';
import 'package:floww/core/workout/widgets/split_check_in_body.dart';
import 'package:floww/core/workout/widgets/muscle_targets_card.dart';
import 'package:floww/core/workout/widgets/todays_workout_summary_card.dart';
import 'package:floww/core/workout/widgets/workout_exercises_card.dart';
import 'package:floww/core/workout/widgets/workout_empty_state_card.dart';
import 'package:floww/core/workout/widgets/workout_shift_card.dart';
import 'package:floww/core/yoga/views/yoga_safety_sheet.dart';
import 'package:floww/navigation/app_router.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class TodaysWorkoutView extends StatelessWidget {
  const TodaysWorkoutView({super.key});

  Future<void> _onAction(
    BuildContext context,
    TodaysWorkoutViewModel viewModel,
  ) async {
    final sessionId = viewModel.sessionId;
    if (viewModel.action == TodaysWorkoutAction.viewSummary &&
        sessionId != null) {
      HapticManager.light();
      NavigationService.instance.push(
        AppRouter.workoutDetails,
        arguments: sessionId,
      );
      return;
    }
    if (await viewModel.needsSafetyCheck()) {
      if (!context.mounted) return;
      final accepted = await YogaSafetySheet.show(context);
      if (!accepted) return;
      await viewModel.acknowledgeSafety();
    }
    HapticManager.medium();
    NavigationService.instance.push(
      AppRouter.activeWorkout,
      arguments: viewModel.activeWorkoutArgs,
    );
  }

  Future<void> _openPlacement(TodaysWorkoutViewModel viewModel) async {
    HapticManager.medium();
    if (!viewModel.isGymPlacement) {
      NavigationService.instance.push(AppRouter.calisthenicsHub);
      return;
    }
    final outcome = await NavigationService.instance.push(
      AppRouter.gymPlacement,
    );
    if (outcome is GymPlacementOutcome) await viewModel.load();
  }

  void _startShort(TodaysWorkoutViewModel viewModel) {
    final args = viewModel.shortWorkoutArgs;
    if (args == null) return;
    HapticManager.medium();
    NavigationService.instance.push(AppRouter.activeWorkout, arguments: args);
  }

  void _startSecondary(TodaysWorkoutViewModel viewModel) {
    final args = viewModel.secondaryWorkoutArgs;
    if (args == null) return;
    HapticManager.medium();
    NavigationService.instance.push(AppRouter.activeWorkout, arguments: args);
  }

  void _openCatchUp(TodaysWorkoutViewModel viewModel) {
    final args = viewModel.catchUpArgs;
    if (args == null) return;
    HapticManager.medium();
    NavigationService.instance.push(AppRouter.todaysWorkout, arguments: args);
  }

  void _openCourse() {
    HapticManager.light();
    NavigationService.instance.push(AppRouter.yogaCourse);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodaysWorkoutViewModel>(
      builder: (context, viewModel, child) {
        final workout = viewModel.workout;
        final errorMessage = viewModel.errorMessage;

        return ImagePrecacher(
          urls: viewModel.imageUrls,
          child: InnerPageScaffold(
            title: viewModel.title,
            onBack: () => NavigationService.instance.pop(),
            footer: workout == null
                ? null
                : PillButton(
                    variant: viewModel.isCompleted || viewModel.isLocked
                        ? PillButtonVariant.neutral
                        : PillButtonVariant.primary,
                    large: true,
                    label: viewModel.startLabel,
                    onPressed: viewModel.isLocked
                        ? null
                        : () => _onAction(context, viewModel),
                  ),
            children: [
              if (viewModel.isLoading)
                const AppSectionLoader()
              else if (errorMessage != null)
                AppErrorCard(message: errorMessage, onRetry: viewModel.load)
              else ...[
                if (viewModel.isLocked) ...[
                  TipCard(title: viewModel.lockedMessage, icon: AppIcons.lock),
                  SizedBox(height: AppSpacing.lg),
                ],
                if (workout == null)
                  WorkoutEmptyStateCard(
                    icon: viewModel.emptyIcon,
                    title: viewModel.emptyTitle,
                    message: viewModel.emptyMessage,
                  )
                else ...[
                  TodaysWorkoutSummaryCard(workout: workout),
                  SizedBox(height: AppSpacing.lg),
                  if (!workout.muscles.targets.isEmpty) ...[
                    MuscleTargetsCard(
                      item: workout.muscles,
                      mesh: viewModel.muscleMap,
                    ),
                    SizedBox(height: AppSpacing.lg),
                  ],
                  WorkoutExercisesCard(
                    sections: workout.sections,
                    countLabel: workout.exerciseCountLabel,
                    onToggleSection: (id) {
                      HapticManager.selection();
                      viewModel.toggleSection(id);
                    },
                  ),
                  SizedBox(height: AppSpacing.lg),
                  TipCard.note(title: workout.insight),
                  if (viewModel.isYogaClass) ...[
                    SizedBox(height: AppSpacing.lg),
                    PillButton(
                      variant: PillButtonVariant.outline,
                      label: viewModel.courseLabel,
                      icon: AppIcons.yoga,
                      onPressed: _openCourse,
                    ),
                  ],
                ],
                if (viewModel.canShift) ...[
                  SizedBox(height: AppSpacing.lg),
                  PremiumGate(
                    capability: PremiumCapability.adaptiveEngine,
                    placeholder: const SizedBox.shrink(),
                    locked: PremiumLockedCard(
                      capability: PremiumCapability.adaptiveEngine,
                      title: viewModel.shiftTitle,
                      message: viewModel.shiftLockedMessage,
                    ),
                    child: WorkoutShiftCard(
                      title: viewModel.shiftTitle,
                      message: viewModel.shiftMessage,
                      actionLabel: viewModel.shiftLabel,
                      isLoading: viewModel.isShifting,
                      onAction: () {
                        HapticManager.medium();
                        viewModel.shiftSchedule();
                      },
                    ),
                  ),
                ],
                if (viewModel.hasPendingCatchUp) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.catchUpTitle,
                    message: viewModel.catchUpMessage,
                    actionLabel: viewModel.catchUpActionLabel,
                    onAction: () => _openCatchUp(viewModel),
                  ),
                ],
                if (viewModel.needsPlacement) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.placementTitle,
                    message: viewModel.placementMessage,
                    actionLabel: viewModel.placementActionLabel,
                    onAction: () => _openPlacement(viewModel),
                  ),
                ],
                if (viewModel.offersStillTrain) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.stillTrainTitle,
                    message: viewModel.stillTrainMessage,
                    actionLabel: viewModel.stillTrainActionLabel,
                    onAction: viewModel.chooseStillTrain,
                  ),
                ],
                if (viewModel.offersSplitCheckIn) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.checkInTitle,
                    message: viewModel.checkInMessage,
                    actionLabel: viewModel.checkInActionLabel,
                    isLoading: viewModel.isSavingCheckIn,
                    byWave: true,
                    onAction: viewModel.saveSplitCheckIn,
                    child: SplitCheckInBody(
                      splitTitle: viewModel.checkInSplitTitle,
                      splits: viewModel.checkInSplits,
                      selectedSplit: viewModel.checkInSplit,
                      onSplit: viewModel.selectCheckInSplit,
                      musclesTitle: viewModel.checkInMusclesTitle,
                      muscles: TodaysWorkoutViewModel.checkInMuscles,
                      selectedMuscles: viewModel.selectedCheckInMuscles,
                      onMuscle: viewModel.toggleCheckInMuscle,
                    ),
                  ),
                ],
                if (viewModel.offersSecondary) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.secondaryTitle,
                    message: viewModel.secondaryMessage,
                    actionLabel: viewModel.secondaryActionLabel,
                    onAction: () => _startSecondary(viewModel),
                  ),
                ],
                if (viewModel.offersShortSession) ...[
                  SizedBox(height: AppSpacing.lg),
                  WorkoutShiftCard(
                    title: viewModel.shortTitle,
                    message: viewModel.shortMessage,
                    actionLabel: viewModel.shortActionLabel,
                    onAction: () => _startShort(viewModel),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
