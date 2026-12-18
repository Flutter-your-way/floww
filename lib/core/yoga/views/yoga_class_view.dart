import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/core/workout/view_models/active_workout_view_model.dart';
import 'package:floww/core/workout/widgets/active_workout_action_bar.dart';
import 'package:floww/core/workout/widgets/active_workout_shell.dart';
import 'package:floww/core/workout/widgets/rest_end_listener.dart';
import 'package:floww/core/workout/widgets/rest_timer_card.dart';
import 'package:floww/core/yoga/models/yoga_class_view_data.dart';
import 'package:floww/core/yoga/view_models/yoga_class_view_model.dart';
import 'package:floww/core/yoga/views/yoga_pose_lesson_sheet.dart';
import 'package:floww/core/workout/widgets/active_set_card.dart';
import 'package:floww/core/yoga/widgets/yoga_guidance_card.dart';
import 'package:floww/core/yoga/widgets/yoga_step_guide.dart';
import 'package:floww/core/yoga/widgets/yoga_up_next_card.dart';
import 'package:floww/config/constants/app_icons.dart';

class YogaClassView extends StatelessWidget {
  const YogaClassView({
    super.key,
    required this.onExit,
    required this.onCancel,
    required this.onFinishEarly,
    required this.onUnwell,
  });

  final VoidCallback onExit;
  final VoidCallback onCancel;
  final VoidCallback onFinishEarly;
  final VoidCallback onUnwell;

  @override
  Widget build(BuildContext context) {
    final workout = context.watch<ActiveWorkoutViewModel>();

    return Consumer<YogaClassViewModel>(
      builder: (context, viewModel, child) {
        final item = viewModel.item;

        return RestEndListener(
          events: viewModel.holdEnded,
          child: ActiveWorkoutShell(
            imageUrls: workout.imageUrls,
            alertEvents: workout.restEnded,
            onExit: onExit,
            onClose: onCancel,
            onUnwell: onUnwell,
            progress: item?.progress ?? 1,
            progressSegments: item?.sectionFills,
            exerciseLabel: item?.poseCounterLabel ?? '',
            setLabel: item?.sectionLabel ?? '',
            showsFinishOverlay: workout.showsFinishOverlay,
            isFinished: workout.isFinished,
            finishSummary: workout.finishSummary,
            actionBar: ActiveWorkoutActionBar(
              label: item?.primaryLabel ?? 'Next',
              isResting: item?.isTransition ?? false,
              isPaused: item?.isPaused ?? false,
              onPrimary: () {
                HapticManager.medium();
                viewModel.next();
              },
              onTogglePause: () {
                HapticManager.light();
                viewModel.togglePause();
              },
              onSkip: () {
                HapticManager.light();
                viewModel.skipPose();
              },
            ),
            children: [
              if (item == null)
                const AppSectionLoader()
              else
                _YogaClassContent(
                  item: item,
                  onAdjustTransition: (steps) {
                    HapticManager.selection();
                    workout.adjustRest(steps);
                  },
                  onSkipTransition: workout.skipRest,
                  onOpenLesson: () => YogaPoseLessonSheet.show(
                    context: context,
                    postureId: item.postureId,
                    profile: viewModel.profile,
                  ),
                  onFinishEarly: workout.canFinishEarly ? onFinishEarly : null,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _YogaClassContent extends StatelessWidget {
  const _YogaClassContent({
    required this.item,
    required this.onAdjustTransition,
    required this.onSkipTransition,
    required this.onOpenLesson,
    required this.onFinishEarly,
  });

  final YogaClassItem item;
  final ValueChanged<int> onAdjustTransition;
  final VoidCallback onSkipTransition;
  final VoidCallback onOpenLesson;
  final VoidCallback? onFinishEarly;

  @override
  Widget build(BuildContext context) {
    final onFinishEarly = this.onFinishEarly;
    final step = item.step;
    final nextUp = item.nextUp;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.isTransition)
          RestTimerCard(
            title: 'TRANSITION',
            secondsLabel: item.transitionLabel,
            nextUpLabel: item.nextUpLabel,
            canShorten: true,
            onSkip: onSkipTransition,
            onAdjust: onAdjustTransition,
          )
        else ...[
          ActiveSetCard(
            key: ValueKey(item.postureId),
            name: item.poseName,
            eyebrow: item.sanskritName,
            metricValue: item.holdTargetLabel,
            metricPrefix: 'Hold',
            metricDetail: item.sectionTitle,
            statusLabel: item.repeatLabel,
            clockLabel: item.holdLabel,
            clockCaption: 'time left',
            progress: item.holdProgress,
            isPaused: item.isPaused,
            imageUrl: item.imageUrl,
            video: item.video,
            isVideoLoading: item.isVideoLoading,
            fallbackIcon: AppIcons.yoga,
            actionIcon: AppIcons.read,
            onAction: onOpenLesson,
            footer: step == null ? null : YogaStepGuide(step: step),
          ),
          SizedBox(height: AppSpacing.lg),
          YogaGuidanceCard(items: item.guidance),
          if (nextUp != null) ...[
            SizedBox(height: AppSpacing.lg),
            YogaUpNextCard(item: nextUp),
          ],
        ],
        SizedBox(height: AppSpacing.xl),
        _ClassActions(onOpenLesson: onOpenLesson, onFinishEarly: onFinishEarly),
      ],
    );
  }
}

class _ClassActions extends StatelessWidget {
  const _ClassActions({required this.onOpenLesson, this.onFinishEarly});

  final VoidCallback onOpenLesson;
  final VoidCallback? onFinishEarly;

  @override
  Widget build(BuildContext context) {
    final onFinishEarly = this.onFinishEarly;

    return Row(
      children: [
        Expanded(
          child: PillButton(
            variant: PillButtonVariant.outline,
            label: 'Lesson',
            icon: AppIcons.read,
            onPressed: onOpenLesson,
          ),
        ),
        if (onFinishEarly != null) ...[
          SizedBox(width: AppSpacing.lg),
          Expanded(
            child: PillButton(
              variant: PillButtonVariant.neutral,
              label: 'End early',
              icon: AppIcons.goal,
              onPressed: onFinishEarly,
            ),
          ),
        ],
      ],
    );
  }
}
