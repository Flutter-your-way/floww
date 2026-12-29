import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/pill_button.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/sheets/app_floating_sheet.dart';
import 'package:floww/config/widgets/sheets/app_sheet_panel.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/program_logo_tile.dart';
import 'package:floww/core/workout/widgets/program_schedule_row.dart';
import 'package:floww/core/workout/widgets/workout_stat_tile.dart';
import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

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
    this.onOpenExercise,
    this.isLocked = false,
  });

  static const String courseLabel = 'View course & asana library';
  static const String startLabel = 'Start program';
  static const String retestLabel = 'Retest my gates';
  static const String unlockLabel = 'Unlock with Premium';

  static Future<void> show({
    required BuildContext context,
    required ProgramDetailItem detail,
    Listenable? listenable,
    ValueGetter<ProgramDetailItem?>? resolve,
    bool isLocked = false,
    VoidCallback? onStart,
    VoidCallback? onCustomize,
    VoidCallback? onDelete,
    VoidCallback? onStop,
    VoidCallback? onCourse,
    VoidCallback? onRetest,
    ValueChanged<int>? onAddToday,
    ValueChanged<String>? onOpenExercise,
  }) {
    var latest = detail;
    Widget sheetFor(ProgramDetailItem current) => ProgramDetailSheet(
      detail: current,
      onStart: onStart,
      onCustomize: onCustomize,
      onDelete: onDelete,
      onStop: onStop,
      onCourse: onCourse,
      onRetest: onRetest,
      onAddToday: onAddToday,
      onOpenExercise: onOpenExercise,
      isLocked: isLocked && !current.isActive,
    );

    return showAppFloatingSheet<void>(
      context: context,
      builder: (_) => listenable == null
          ? sheetFor(detail)
          : ListenableBuilder(
              listenable: listenable,
              builder: (_, _) {
                latest = resolve?.call() ?? latest;
                return sheetFor(latest);
              },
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
  final ValueChanged<String>? onOpenExercise;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final warning = detail.warning;
    final onCourse = this.onCourse;
    final onRetest = detail.canRetest ? this.onRetest : null;
    final onAddToday = detail.canAddToday ? this.onAddToday : null;
    final addTodayNote = detail.addTodayNote;

    return AppFloatingSheet(
      animateResize: false,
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
          size: detail.isWave ? AppSizes.s44 : AppSizes.s56,
        ),
        closeButtonSize: AppSizes.s36,
        closeIconSize: AppIconSizes.md,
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
                icon: AppIcons.program,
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
              ProgramScheduleRow(
                item: detail.schedule[i],
                onAddToday: onAddToday == null
                    ? null
                    : () => onAddToday(detail.schedule[i].dayIndex),
                onOpenExercise: onOpenExercise,
              ),
            ],
            if (onCourse != null) ...[
              SizedBox(height: AppSpacing.xl),
              PillButton(
                variant: PillButtonVariant.outline,
                label: courseLabel,
                icon: AppIcons.yoga,
                onPressed: onCourse,
              ),
            ],
          ],
        ),
        footer: !detail.canStart
            ? null
            : _ProgramActions(
                detail: detail,
                isLocked: isLocked,
                onStart: onStart,
                onCustomize: detail.canCustomize ? onCustomize : null,
                onStop: detail.isActive ? onStop : null,
                onDelete: detail.isCustom ? onDelete : null,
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
          AppGlyph(
            AppIcons.warning,
            size: AppIconSizes.sm,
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

class _ProgramActions extends StatelessWidget {
  const _ProgramActions({
    required this.detail,
    required this.isLocked,
    required this.onStart,
    required this.onCustomize,
    required this.onStop,
    required this.onDelete,
  });

  static const int _startFlex = 3;
  static const int _deleteFlex = 2;

  final ProgramDetailItem detail;
  final bool isLocked;
  final VoidCallback? onStart;
  final VoidCallback? onCustomize;
  final VoidCallback? onStop;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final startButton = detail.isActive
        ? null
        : PillButton(
            label: isLocked
                ? ProgramDetailSheet.unlockLabel
                : ProgramDetailSheet.startLabel,
            icon: isLocked ? AppIcons.lock : AppIcons.play,
            onPressed: onStart,
          );
    final deleteButton = onDelete == null
        ? null
        : PillButton(
            variant: PillButtonVariant.outline,
            height: startButton != null && onCustomize == null
                ? null
                : AppSizes.s44,
            label: 'Delete',
            icon: AppIcons.trash,
            labelColor: colors.destructiveBorder,
            iconColor: colors.destructiveBorder,
            onPressed: onDelete,
          );

    if (startButton != null && deleteButton != null && onCustomize == null) {
      return Row(
        children: [
          Expanded(flex: _startFlex, child: startButton),
          SizedBox(width: AppSpacing.md),
          Expanded(flex: _deleteFlex, child: deleteButton),
        ],
      );
    }

    final others = [
      if (onCustomize != null)
        PillButton(
          variant: PillButtonVariant.outline,
          height: AppSizes.s44,
          label: detail.isCustom ? 'Edit' : 'Customize',
          icon: AppIcons.filter,
          onPressed: onCustomize,
        ),
      if (onStop != null)
        PillButton(
          variant: PillButtonVariant.outline,
          height: AppSizes.s44,
          label: 'Stop',
          icon: AppIcons.stop,
          labelColor: colors.destructiveBorder,
          iconColor: colors.destructiveBorder,
          onPressed: onStop,
        ),
      ?deleteButton,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?startButton,
        if (startButton != null && others.isNotEmpty)
          SizedBox(height: AppSpacing.md),
        if (others.isNotEmpty)
          Row(
            children: [
              for (var i = 0; i < others.length; i++) ...[
                if (i > 0) SizedBox(width: AppSpacing.md),
                Expanded(child: others[i]),
              ],
            ],
          ),
      ],
    );
  }
}
