import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/buttons/select_buttons/weekday_picker.dart';
import 'package:floww/config/widgets/placeholders/app_error_card.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/workout/view_models/program_editor_view_model.dart';
import 'package:floww/core/workout/views/add_exercise_sheet.dart';
import 'package:floww/core/workout/views/program_exercise_sheet.dart';
import 'package:floww/core/workout/widgets/program_editor_day_card.dart';
import 'package:floww/core/workout/widgets/program_editor_section.dart';
import 'package:floww/core/workout/widgets/program_name_field.dart';
import 'package:floww/core/workout/widgets/program_option_grid.dart';
import 'package:floww/core/workout/widgets/value_stepper.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';

class ProgramEditorView extends StatelessWidget {
  const ProgramEditorView({super.key});

  static const int _goalColumns = 3;
  static const int _levelColumns = 2;

  void _addExercise(
    BuildContext context,
    ProgramEditorViewModel viewModel,
    int weekday,
  ) {
    HapticManager.light();
    AddExerciseSheet.show(
      context: context,
      sections: viewModel.sections,
      initialSectionId: viewModel.defaultSectionId,
      submitLabel: 'Add to Program',
      discipline: viewModel.discipline,
      onAdd: (sectionId, exercise) =>
          viewModel.addExercise(weekday, sectionId, exercise),
    );
  }

  void _editExercise(
    BuildContext context,
    ProgramEditorViewModel viewModel,
    int weekday,
    int index,
  ) {
    HapticManager.light();
    ProgramExerciseSheet.show(
      context: context,
      viewModel: viewModel,
      weekday: weekday,
      index: index,
    );
  }

  Future<void> _save(ProgramEditorViewModel viewModel) async {
    HapticManager.medium();
    final id = await viewModel.save();
    if (id == null) return;
    HapticManager.success();
    NavigationService.instance.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProgramEditorViewModel>(
      builder: (context, viewModel, child) {
        final colors = context.colors;
        final errorMessage = viewModel.errorMessage;
        final validation = viewModel.validationMessage;
        final currentNote = viewModel.currentNote;

        return InnerPageScaffold(
          title: viewModel.title,
          onBack: () => NavigationService.instance.pop(),
          opaqueFooter: validation != null,
          footer: viewModel.isLoading
              ? null
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (validation != null) ...[
                      Text(
                        validation,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySmallMedium.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      SizedBox(height: AppSpacing.lg),
                    ],
                    PillButton(
                      label: viewModel.saveLabel,
                      icon: AppIcons.check,
                      isLoading: viewModel.isSaving,
                      onPressed: viewModel.canSave
                          ? () => _save(viewModel)
                          : null,
                    ),
                  ],
                ),
          children: [
            if (viewModel.isLoading)
              const AppSectionLoader()
            else ...[
              if (errorMessage != null) ...[
                AppErrorCard(message: errorMessage, onRetry: viewModel.load),
                SizedBox(height: AppSpacing.xl2),
              ],
              if (currentNote != null) ...[
                Text(
                  currentNote,
                  style: AppTypography.bodySmallRegularTight.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                SizedBox(height: AppSpacing.xl2),
              ],
              ProgramNameField(
                name: viewModel.name,
                hint: viewModel.nameHint,
                onChanged: viewModel.setName,
              ),
              ProgramEditorSection(
                title: viewModel.goalLabel,
                child: ProgramOptionGrid(
                  options: viewModel.goalOptions,
                  columns: _goalColumns,
                  onSelected: viewModel.selectGoal,
                ),
              ),
              ProgramEditorSection(
                title: viewModel.levelLabel,
                child: ProgramOptionGrid(
                  options: viewModel.levelOptions,
                  columns: _levelColumns,
                  onSelected: viewModel.selectLevel,
                ),
              ),
              ProgramEditorSection(
                title: viewModel.lengthLabel,
                trailing: ValueStepper(
                  target: viewModel.weeksTarget,
                  onAdjust: viewModel.adjustWeeks,
                  isInline: true,
                ),
              ),
              ProgramEditorSection(
                title: viewModel.daysLabel,
                trailing: Text(
                  viewModel.daysHint,
                  style: AppTypography.bodySmallMedium.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                child: WeekdayPicker(
                  items: viewModel.weekdayItems,
                  onToggle: viewModel.toggleWeekday,
                ),
              ),
              for (final day in viewModel.days) ...[
                SizedBox(height: AppSpacing.lg),
                ProgramEditorDayCard(
                  key: ValueKey(day.weekday),
                  day: day,
                  nameHint: viewModel.dayNameHint,
                  addLabel: viewModel.addExerciseLabel,
                  onRename: (name) => viewModel.renameDay(day.weekday, name),
                  onEditExercise: (index) =>
                      _editExercise(context, viewModel, day.weekday, index),
                  onAddExercise: () =>
                      _addExercise(context, viewModel, day.weekday),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}
