import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/widgets/placeholders/app_section_loader.dart';
import 'package:floww/config/widgets/scaffolds/inner_page_scaffold.dart';
import 'package:floww/core/nutrition/view_models/diet_plan_view_model.dart';
import 'package:floww/core/nutrition/widgets/diet_plan_widgets.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/custom_button.dart';
import 'package:floww/config/widgets/cards/app_empty_state_card.dart';
import 'package:floww/navigation/services/navigation_service.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class DietPlanView extends StatelessWidget {
  const DietPlanView({super.key});

  static const String pageTitle = '30-Day WAVE Diet Plan';

  @override
  Widget build(BuildContext context) {
    return Consumer<DietPlanViewModel>(
      builder: (context, viewModel, child) {
        return InnerPageScaffold(
          title: pageTitle,
          onBack: () => NavigationService.instance.pop(),
          children: [
            if (viewModel.isLoading)
              const AppSectionLoader()
            else if (!viewModel.hasPlan)
              AppEmptyStateCard(
                title: 'No diet plan yet',
                message: viewModel.emptyMessage,
              )
            else ...[
              Row(
                children: [
                  AppGlyph(
                    AppIcons.calendar,
                    color: context.colors.textSecondary,
                    size: AppIconSizes.sm,
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      viewModel.createdLabel,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              if (viewModel.isFinished) ...[
                AppEmptyStateCard(
                  title: viewModel.finishedTitle,
                  message: viewModel.finishedMessage,
                  icon: AppIcons.trophy,
                ),
                SizedBox(height: AppSpacing.md),
                CustomButton(
                  text: viewModel.restartLabel,
                  isLoading: viewModel.isRestarting,
                  onPressed: viewModel.restart,
                ),
                SizedBox(height: AppSpacing.lg),
              ],
              DietPlanProgressCard(
                progressLabel: viewModel.progressLabel,
                percentLabel: viewModel.percentLabel,
                progress: viewModel.progress,
                startLabel: viewModel.startLabel,
                endLabel: viewModel.endLabel,
              ),
              for (final day in viewModel.days) ...[
                SizedBox(height: AppSpacing.md),
                DietPlanDayCard(
                  day: day,
                  onTap: () => viewModel.toggleDay(day.dayNumber),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}
