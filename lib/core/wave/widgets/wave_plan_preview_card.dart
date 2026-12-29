import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/chips/app_status_chip.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';
import 'package:floww/core/wave/models/wave_plan_preview.dart';
import 'package:floww/core/wave/widgets/wave_card.dart';
import 'package:floww/core/wave/widgets/wave_full_plan_sheet.dart';
import 'package:floww/core/wave/widgets/wave_plan_day_list.dart';
import 'package:floww/core/wave/widgets/wave_plan_stats.dart';

class WavePlanPreviewCard extends StatelessWidget {
  const WavePlanPreviewCard({
    super.key,
    required this.title,
    required this.detail,
    required this.preview,
    required this.approveLabel,
    required this.dismissLabel,
    required this.isResolved,
    required this.onApprove,
    required this.onDismiss,
  });

  final String title;
  final String detail;
  final WavePlanPreview preview;
  final String approveLabel;
  final String dismissLabel;
  final bool isResolved;
  final VoidCallback onApprove;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final week = preview.days.take(DateTime.daysPerWeek).toList();
    final hasMore = preview.days.length > week.length;

    return WaveCard(
      headerColor: colors.tint,
      borderColor: colors.borderGlow,
      header: _Header(title: title, preview: preview),
      sections: [
        WaveCardSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: WaveSectionLabel(
                      label:
                          'YOUR ${preview.startsLater ? 'FIRST' : 'NEXT'} ${week.length} DAYS',
                    ),
                  ),
                  Text(
                    WavePlanPreview.balanceOf(week),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              WavePlanDayList(days: week, discipline: preview.discipline),
              if (hasMore) ...[
                SizedBox(height: AppSpacing.xl),
                PillButton(
                  variant: PillButtonVariant.glass,
                  label:
                      'See ${preview.showsWholePlan ? 'all' : 'the first'} ${preview.days.length} days',
                  height: AppSizes.s36,
                  labelStyle: AppTypography.bodySmallSemiBold,
                  labelColor: colors.textPrimary,
                  onPressed: () => WaveFullPlanSheet.show(
                    context: context,
                    preview: preview,
                    approveLabel: approveLabel,
                    onApprove: isResolved ? null : onApprove,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (preview.notes.isNotEmpty)
          _PointsSection(
            label: 'BEFORE YOU APPROVE',
            icon: AppIcons.info,
            points: preview.notes,
          ),
        _PointsSection(
          label: 'WHY THIS PLAN',
          icon: AppIcons.check,
          points: preview.reasons,
        ),
        if (!isResolved)
          _Approval(
            detail: detail,
            approveLabel: approveLabel,
            dismissLabel: dismissLabel,
            onApprove: onApprove,
            onDismiss: onDismiss,
          ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.preview});

  final String title;
  final WavePlanPreview preview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypography.heading4SemiBold.copyWith(
                  color: context.colors.textPrimary,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            AppStatusChip(
              label: preview.level,
              variant: AppStatusChipVariant.outlined,
              height: AppSizes.s24,
              labelStyle: AppTypography.bodySmallSemiBold,
            ),
          ],
        ),
        SizedBox(height: AppSpacing.lg),
        WavePlanStats(stats: preview.stats),
      ],
    );
  }
}

class _Approval extends StatelessWidget {
  const _Approval({
    required this.detail,
    required this.approveLabel,
    required this.dismissLabel,
    required this.onApprove,
    required this.onDismiss,
  });

  static const int _approveFlex = 3;
  static const int _dismissFlex = 2;
  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );

  final String detail;
  final String approveLabel;
  final String dismissLabel;
  final VoidCallback onApprove;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return WaveCardSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                flex: _approveFlex,
                child: PillButton(
                  variant: PillButtonVariant.primary,
                  large: false,
                  label: approveLabel,
                  height: AppSizes.s40,
                  padding: _buttonPadding,
                  labelStyle: AppTypography.bodyMediumBold,
                  onPressed: onApprove,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                flex: _dismissFlex,
                child: PillButton(
                  variant: PillButtonVariant.glass,
                  label: dismissLabel,
                  height: AppSizes.s40,
                  padding: _buttonPadding,
                  labelStyle: AppTypography.bodyMediumBold,
                  labelColor: colors.textPrimary,
                  onPressed: onDismiss,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.textSubtle,
            ),
          ),
        ],
      ),
    );
  }
}

class _PointsSection extends StatelessWidget {
  const _PointsSection({
    required this.label,
    required this.icon,
    required this.points,
  });

  final String label;
  final IconData icon;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return WaveCardSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          WaveSectionLabel(label: label),
          for (final point in points) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppGlyph(icon, size: AppIconSizes.sm),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(point, style: context.textTheme.bodyMedium),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
