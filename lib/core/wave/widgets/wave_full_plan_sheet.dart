import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/config/widgets/theme/sheet_theme.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/wave/widgets/wave_plan_day_list.dart';
import 'package:floww/core/workout/models/workout_discipline.dart';

class WaveFullPlanSheet extends StatelessWidget {
  const WaveFullPlanSheet({
    super.key,
    required this.preview,
    required this.approveLabel,
    this.onApprove,
  });

  static const double _heightFactor = 0.88;

  final WavePlanPreview preview;
  final String approveLabel;
  final VoidCallback? onApprove;

  static Future<void> show({
    required BuildContext context,
    required WavePlanPreview preview,
    required String approveLabel,
    VoidCallback? onApprove,
  }) async {
    final forcedMode = SheetTheme.forcedModeOf(context);

    final isApproved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.colors.scrim,
      builder: (_) => SheetTheme(
        forcedMode: forcedMode,
        child: WaveFullPlanSheet(
          preview: preview,
          approveLabel: approveLabel,
          onApprove: onApprove,
        ),
      ),
    );
    if (isApproved ?? false) onApprove?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final weeks = preview.weeks;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _heightFactor,
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: AppShapes.decoration(
          color: colors.backgroundSecondary,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: AppSheetPanel(
          title: preview.showsWholePlan
              ? 'Your ${preview.days.length}-day plan'
              : 'Your first ${preview.days.length} days',
          subtitle: preview.summary,
          onClose: () => Navigator.of(context).pop(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, week) in weeks.indexed) ...[
                if (index > 0) SizedBox(height: AppSpacing.lg),
                _WeekCard(
                  number: index + 1,
                  days: week,
                  discipline: preview.discipline,
                ),
              ],
            ],
          ),
          footer: onApprove == null
              ? null
              : PillButton(
                  variant: PillButtonVariant.primary,
                  large: false,
                  label: approveLabel,
                  height: AppSizes.s48,
                  labelStyle: AppTypography.bodyLargeBold,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.number,
    required this.days,
    required this.discipline,
  });

  final int number;
  final List<WavePlanPreviewDay> days;
  final WorkoutDiscipline discipline;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Week $number',
                  style: AppTypography.bodyLargeBold.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              Text(
                WavePlanPreview.rangeOf(days),
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.textSubtle,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          WavePlanDayList(days: days, discipline: discipline),
        ],
      ),
    );
  }
}
