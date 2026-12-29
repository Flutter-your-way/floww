import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/destructive_pill_button.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/config/widgets/sheets/app_confirm_sheet.dart';
import 'package:floww/core/habits/view_models/habit_details_view_model.dart';
import 'package:floww/core/habits/views/edit_habit_sheet.dart';
import 'package:floww/core/habits/views/log_habit_sheet.dart';
import 'package:floww/core/habits/widgets/habit_detail_header_card.dart';
import 'package:floww/core/habits/widgets/habit_dot_calendar_card.dart';
import 'package:floww/core/habits/widgets/habit_nudge_card.dart';
import 'package:floww/core/habits/widgets/habit_quit_card.dart';
import 'package:floww/core/habits/widgets/habit_recovery_card.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class HabitDetailsView extends StatelessWidget {
  const HabitDetailsView({super.key});

  void _openEdit(BuildContext context, HabitDetailsViewModel viewModel) {
    HapticManager.light();
    EditHabitSheet.show(context: context, viewModel: viewModel);
  }

  void _openLog(BuildContext context, HabitDetailsViewModel viewModel) {
    HapticManager.light();
    LogHabitSheet.show(context: context, viewModel: viewModel);
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HabitDetailsViewModel viewModel,
  ) async {
    HapticManager.light();
    final choice = await AppConfirmSheet.show(
      context,
      title: viewModel.deleteLabel,
      message:
          'This removes ${viewModel.habitTitle} from your daily habits. '
          'Your past logs stay in your history.',
      confirmLabel: 'Delete',
      alternateLabel: 'Keep',
      isDestructive: true,
    );
    if (choice != AppConfirmChoice.confirm) return;
    await viewModel.deleteHabit();
    NavigationService.instance.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitDetailsViewModel>(
      builder: (context, viewModel, child) {
        final errorMessage = viewModel.errorMessage;
        final actionMessage = viewModel.actionMessage;
        final nudge = viewModel.nudge;

        return InnerPageScaffold(
          title: viewModel.title,
          onBack: () => NavigationService.instance.pop(),
          children: [
            if (viewModel.isLoading)
              const AppSectionLoader()
            else if (errorMessage != null)
              AppErrorCard(message: errorMessage, onRetry: viewModel.retry)
            else if (!viewModel.hasHabit)
              TipCard.note(title: viewModel.missingLabel)
            else ...[
              if (actionMessage != null) ...[
                AppErrorCard(message: actionMessage),
                SizedBox(height: AppSpacing.lg),
              ],
              HabitDetailHeaderCard(
                icon: viewModel.habitIcon,
                color: viewModel.habitColor,
                emoji: viewModel.habitEmoji,
                title: viewModel.habitTitle,
                description: viewModel.habitDescription,
                editLabel: viewModel.editLabel,
                stats: viewModel.stats,
                onEdit: () => _openEdit(context, viewModel),
              ),
              SizedBox(height: AppSpacing.lg),
              if (nudge != null) ...[
                HabitNudgeCard(item: nudge, onDismiss: viewModel.dismissNudge),
                SizedBox(height: AppSpacing.lg),
              ],
              if (viewModel.isQuit)
                HabitQuitCard(
                  title: viewModel.quitTitle,
                  dayLabel: viewModel.quitDayLabel,
                  progress: viewModel.quitProgress,
                  slipLabel: viewModel.quitSlipLabel,
                  actionLabel: viewModel.slipActionLabel,
                  onAction: () {
                    HapticManager.light();
                    viewModel.toggleSlip();
                  },
                  isAchieved: viewModel.isQuitAchieved,
                  achievedTitle: viewModel.quitAchievedTitle,
                  achievedMessage: viewModel.quitAchievedMessage,
                )
              else
                PillButton(
                  label: viewModel.logLabel,
                  icon: AppIcons.plus,
                  onPressed: () => _openLog(context, viewModel),
                ),
              if (viewModel.hasRecoveryHistory) ...[
                SizedBox(height: AppSpacing.lg),
                HabitRecoveryCard(
                  title: viewModel.recoveryTitle,
                  stats: viewModel.recoveryStats,
                  runsLabel: viewModel.recoveryRunsLabel,
                  runs: viewModel.recoveryRuns,
                  message: viewModel.recoveryMessage,
                ),
              ],
              SizedBox(height: AppSpacing.lg),
              HabitDotCalendarCard(
                title: viewModel.progressTitle,
                periods: viewModel.periods,
                period: viewModel.period,
                periodLabelOf: viewModel.periodLabelOf,
                onSelectPeriod: viewModel.selectPeriod,
                rangeTitle: viewModel.rangeTitle,
                rangeCaption: viewModel.rangeCaption,
                movedBack: viewModel.movedBack,
                canGoPrevious: viewModel.canGoPrevious,
                canGoNext: viewModel.canGoNext,
                onPrevious: viewModel.goPrevious,
                onNext: viewModel.goNext,
                data: viewModel.calendar,
                legend: viewModel.legend,
              ),
              SizedBox(height: AppSpacing.lg),
              TipCard.wave(
                title: viewModel.aboutTitle,
                message: viewModel.aboutMessage,
              ),
              SizedBox(height: AppSpacing.lg),
              DestructivePillButton(
                label: viewModel.deleteLabel,
                icon: AppIcons.trash,
                onPressed: () => _confirmDelete(context, viewModel),
              ),
            ],
          ],
        );
      },
    );
  }
}
