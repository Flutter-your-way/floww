import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/core/habits/models/habit_draft.dart';
import 'package:floww/core/habits/view_models/custom_habit_view_model.dart';
import 'package:floww/core/habits/view_models/habit_look_view_model.dart';
import 'package:floww/core/habits/view_models/habit_rules_view_model.dart';
import 'package:floww/core/habits/widgets/habit_form_panel.dart';

typedef CustomHabitCallback = Future<void> Function(HabitDraft draft);

class CustomHabitSheet extends StatelessWidget {
  const CustomHabitSheet({super.key, required this.onCreate});

  final CustomHabitCallback onCreate;

  static Future<void> show({
    required BuildContext context,
    required CustomHabitCallback onCreate,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => HabitRulesViewModel()),
          ChangeNotifierProvider(create: (_) => HabitLookViewModel()),
          ChangeNotifierProvider(
            create: (context) => CustomHabitViewModel(
              context.read<HabitRulesViewModel>(),
              context.read<HabitLookViewModel>(),
            ),
          ),
        ],
        child: CustomHabitSheet(onCreate: onCreate),
      ),
    );
  }

  Future<void> _submit(
    BuildContext context,
    CustomHabitViewModel viewModel,
  ) async {
    final draft = viewModel.buildDraft();
    if (draft == null) return;
    await onCreate(draft);
    if (context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<CustomHabitViewModel, HabitRulesViewModel>(
      builder: (context, viewModel, rules, child) => HabitFormPanel(
        title: viewModel.title,
        subtitle: viewModel.subtitle,
        submitLabel: viewModel.submitLabel,
        submitIcon: AppIcons.plus,
        onNameChanged: viewModel.updateName,
        onDescriptionChanged: viewModel.updateDescription,
        onTargetChanged: viewModel.updateTarget,
        onSubmit: viewModel.canSubmit
            ? () => _submit(context, viewModel)
            : null,
      ),
    );
  }
}
