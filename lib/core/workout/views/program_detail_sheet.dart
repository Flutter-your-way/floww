import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/program_logo_tile.dart';
import 'package:floww/core/workout/widgets/workout_stat_tile.dart';

class ProgramDetailSheet extends StatelessWidget {
  const ProgramDetailSheet({
    super.key,
    required this.detail,
    this.onStart,
    this.onCustomize,
    this.onDelete,
    this.onStop,
    this.onCourse,
    this.onRetest,
    this.onAddToday,
    this.isLocked = false,
  });

  static const String courseLabel = 'View course & asana library';
  static const String startLabel = 'Start program';
  static const String retestLabel = 'Retest my gates';
  static const String unlockLabel = 'Unlock with Premium';

  static Future<void> show({
    required BuildContext context,
    required ProgramDetailItem detail,
    bool isLocked = false,
    VoidCallback? onStart,
    VoidCallback? onCustomize,
    VoidCallback? onDelete,
    VoidCallback? onStop,
    VoidCallback? onCourse,
    VoidCallback? onRetest,
    ValueChanged<int>? onAddToday,
  }) {
    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => ProgramDetailSheet(
        detail: detail,
        onStart: onStart,
        onCustomize: onCustomize,
        onDelete: onDelete,
        onStop: onStop,
        onCourse: onCourse,
        onRetest: onRetest,
        onAddToday: onAddToday,
        isLocked: isLocked,
      ),
    );
  }

  final ProgramDetailItem detail;
  final VoidCallback? onStart;
  final VoidCallback? onCustomize;
  final VoidCallback? onDelete;
  final VoidCallback? onStop;
  final VoidCallback? onCourse;
  final VoidCallback? onRetest;
  final ValueChanged<int>? onAddToday;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final warning = detail.warning;
    final onDelete = this.onDelete;
    final onStop = this.onStop;
    final onCourse = this.onCourse;
    final onRetest = detail.canRetest ? this.onRetest : null;
    final onAddToday = detail.canAddToday ? this.onAddToday : null;
    final addTodayNote = detail.addTodayNote;

    return AppFloatingSheet(
      child: AppSheetPanel(
        title: detail.name,
        eyebrow: detail.eyebrow,
        subtitle: detail.description,
        titleStyle: context.textTheme.headlineSmall,
        isProminent: true,
        leading: ProgramLogoTile(
          imageUrl: detail.logo,
          isHighlighted: true,
          isWave: detail.isWave,
          size: AppSizes.s72,
        ),
        closeButtonSize: AppSizes.s36,
        closeIconSize: AppSizes.s20,
        onClose: () => Navigator.of(context).maybePop(),
        body: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProgramStatsBox(stats: detail.stats),
            if (warning != null) ...[
              SizedBox(height: AppSpacing.lg),
              _ProgramWarningBox(message: warning),
            ],
            if (onRetest != null) ...[
              SizedBox(height: AppSpacing.md),
              PillButton(
                variant: PillButtonVariant.outline,
                label: retestLabel,
                icon: Icons.fact_check_outlined,
                onPressed: onRetest,
              ),
            ],
            SizedBox(height: AppSpacing.xl2),
            SectionLabel(label: detail.scheduleLabel),
            if (addTodayNote != null) ...[
              SizedBox(height: AppSpacing.xs),
              Text(
                addTodayNote,
                style: AppTypography.bodySmallRegularTight.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: AppSpacing.md),
            for (var i = 0; i < detail.schedule.length; i++) ...[
              if (i > 0) SizedBox(height: AppSpacing.md),
              _ScheduleRow(
                item: detail.schedule[i],
                onAddToday: onAddToday == null
                    ? null
                    : () => onAddToday(detail.schedule[i].dayIndex),
              ),
            ],
            if (onCourse != null) ...[
              SizedBox(height: AppSpacing.xl),
              PillButton(
                variant: PillButtonVariant.outline,
                label: courseLabel,
                icon: Icons.self_improvement,
                onPressed: onCourse,
              ),
            ],
          ],
        ),
        footer: !detail.canStart
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!detail.isActive)
                    PillButton(
                      label: isLocked ? unlockLabel : startLabel,
                      icon: isLocked
                          ? Icons.lock_rounded
                          : Icons.play_arrow_rounded,
                      onPressed: onStart,
                    ),
                  if (!detail.isActive) SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      if (detail.canCustomize)
                        Expanded(
                          child: PillButton(
                            variant: PillButtonVariant.outline,
                            height: AppSizes.s44,
                            label: detail.isCustom ? 'Edit' : 'Customize',
                            icon: Icons.tune_rounded,
                            onPressed: onCustomize,
                          ),
                        ),
                      if (detail.isActive && onStop != null) ...[
                        if (detail.canCustomize) SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: PillButton(
                            variant: PillButtonVariant.outline,
                            height: AppSizes.s44,
                            label: 'Stop',
                            icon: Icons.stop_rounded,
                            labelColor: colors.destructiveBorder,
                            iconColor: colors.destructiveBorder,
                            onPressed: onStop,
                          ),
                        ),
                      ],
                      if (detail.isCustom && onDelete != null) ...[
                        if (detail.canCustomize || detail.isActive)
                          SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: PillButton(
                            variant: PillButtonVariant.outline,
                            height: AppSizes.s44,
                            label: 'Delete',
                            icon: Icons.delete_outline_rounded,
                            labelColor: colors.destructiveBorder,
                            iconColor: colors.destructiveBorder,
                            onPressed: onDelete,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.item, this.onAddToday});

  static const String _addLabel = 'Today';

  final ProgramScheduleItem item;
  final VoidCallback? onAddToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onAddToday = this.onAddToday;

    return PressScale(
      onTap: onAddToday,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: AppShapes.decoration(
          color: colors.backgroundPrimary,
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
        ),
        child: Row(
          children: [
            SizedBox(
              width: AppSizes.s40,
              child: Text(
                item.weekdayLabel,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.name,
                    style: AppTypography.labelLargeSemiBold.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    item.detail,
                    style: AppTypography.bodySmallRegularTight.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (onAddToday != null) ...[
              SizedBox(width: AppSpacing.md),
              Icon(
                Icons.add_circle_outline_rounded,
                size: AppSizes.s20,
                color: colors.primaryAlt,
              ),
              SizedBox(width: AppSpacing.xs),
              Text(
                _addLabel,
                style: AppTypography.captionSemiBold.copyWith(
                  color: colors.primaryAlt,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgramStatsBox extends StatelessWidget {
  const _ProgramStatsBox({required this.stats});

  final List<WorkoutStatItem> stats;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppShapes.decoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < stats.length; i++) ...[
            if (i > 0) ...[
              SizedBox(width: AppSpacing.lg),
              Container(
                width: AppSizes.s1,
                height: AppSizes.s44,
                color: colors.borderMedium,
              ),
              SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: WorkoutStatTile(
                stat: stats[i],
                titleStyle: context.textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgramWarningBox extends StatelessWidget {
  const _ProgramWarningBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: AppShapes.decoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: colors.accentOrange, width: AppSizes.s1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: AppSizes.s16,
            color: colors.accentOrangeLight,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.accentOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
