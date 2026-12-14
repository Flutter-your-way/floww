import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/widgets/progress/app_progress_ring.dart';
import 'package:floww/core/habits/models/habit_day.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/widgets/habit_status_icon.dart';

class HabitHeatmapTooltipOverlay extends StatelessWidget {
  const HabitHeatmapTooltipOverlay({
    super.key,
    required this.anchor,
    required this.cell,
  });

  final Rect anchor;
  final HabitHeatmapCell cell;

  @override
  Widget build(BuildContext context) {
    final overlayBox = Overlay.of(context).context.findRenderObject();
    final shift = overlayBox is RenderBox
        ? overlayBox.globalToLocal(Offset.zero)
        : Offset.zero;

    return IgnorePointer(
      child: CustomSingleChildLayout(
        delegate: _TooltipLayout(
          anchor: anchor.shift(shift),
          padding: MediaQuery.paddingOf(context),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.press,
          curve: AppMotion.expandCurve,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(
              scale:
                  AppMotion.tooltipStartScale +
                  (1 - AppMotion.tooltipStartScale) * value,
              child: child,
            ),
          ),
          child: HabitHeatmapTooltip(cell: cell),
        ),
      ),
    );
  }
}

class _TooltipLayout extends SingleChildLayoutDelegate {
  const _TooltipLayout({required this.anchor, required this.padding});

  static const double _gap = AppSpacing.md;
  static const double _edge = AppSpacing.xl;

  final Rect anchor;
  final EdgeInsets padding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(
        constraints.biggest,
      ).deflate(const EdgeInsets.symmetric(horizontal: _edge));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxX = math.max(_edge, size.width - childSize.width - _edge);
    final x = (anchor.center.dx - childSize.width / 2).clamp(_edge, maxX);
    final top = padding.top + _edge;
    final above = anchor.top - _gap - childSize.height;
    if (above >= top) return Offset(x, above);
    final maxY = math.max(
      top,
      size.height - padding.bottom - childSize.height - _edge,
    );
    return Offset(x, (anchor.bottom + _gap).clamp(top, maxY));
  }

  @override
  bool shouldRelayout(_TooltipLayout oldDelegate) =>
      oldDelegate.anchor != anchor || oldDelegate.padding != padding;
}

class HabitHeatmapTooltip extends StatelessWidget {
  const HabitHeatmapTooltip({super.key, required this.cell});

  static const List<HabitDayStatus> _countedStatuses = [
    HabitDayStatus.completed,
    HabitDayStatus.partial,
    HabitDayStatus.missed,
  ];

  final HabitHeatmapCell cell;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final counts = [
      for (final status in _countedStatuses)
        if (cell.countOf(status) > 0) status,
    ];

    return Container(
      width: AppSizes.s280,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: AppShapes.decoration(
        color: colors.backgroundSecondary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: colors.borderGlow, width: AppSizes.s1),
        shadows: [
          BoxShadow(color: colors.scrim, blurRadius: AppSizes.s32),
          BoxShadow(
            color: colors.primary.withValues(alpha: AppOpacity.softGlow),
            blurRadius: AppSizes.s24,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TooltipHeader(cell: cell),
          if (counts.isNotEmpty) ...[
            SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final status in counts)
                  _StatusCountPill(status: status, count: cell.countOf(status)),
              ],
            ),
          ],
          if (cell.entries.isNotEmpty) ...[
            SizedBox(height: AppSpacing.lg),
            Container(height: AppSizes.s1, color: colors.borderSubtle),
            for (final entry in cell.entries) ...[
              SizedBox(height: AppSpacing.lg),
              _TooltipEntry(entry: entry),
            ],
          ],
        ],
      ),
    );
  }
}

class _TooltipHeader extends StatelessWidget {
  const _TooltipHeader({required this.cell});

  final HabitHeatmapCell cell;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                cell.weekdayLabel,
                style: AppTypography.captionSemiBold.copyWith(
                  color: cell.isToday ? colors.primary : colors.textSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                cell.dateLabel,
                style: AppTypography.bodyLargeBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                cell.summaryLabel,
                style: AppTypography.captionMediumSmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.lg),
        AppProgressRing(
          progress: cell.completion,
          size: AppSizes.s48,
          strokeWidth: AppSizes.s4,
          trackColor: colors.borderSubtle,
          glowColor: colors.primary,
          child: Text(
            cell.percentLabel,
            style: AppTypography.captionSemiBold.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusCountPill extends StatelessWidget {
  const _StatusCountPill({required this.status, required this.count});

  static const double _partialProgress = 0.7;

  final HabitDayStatus status;
  final int count;

  String get _label => switch (status) {
    HabitDayStatus.completed => 'Done',
    HabitDayStatus.partial => 'Partial',
    HabitDayStatus.missed => 'Missed',
    HabitDayStatus.rest => 'Rest',
    HabitDayStatus.upcoming => 'Upcoming',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: AppShapes.decoration(
        color: colors.backgroundElevated,
        borderRadius: BorderRadius.circular(AppRadius.full),
        side: BorderSide(color: colors.borderSubtle, width: AppSizes.s1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HabitStatusIcon(
            status: status,
            progress: _partialProgress,
            size: AppSizes.s10,
            strokeWidth: AppSizes.s1,
          ),
          SizedBox(width: AppSpacing.xs),
          Text(
            '$count $_label',
            style: AppTypography.captionMediumSmall.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TooltipEntry extends StatelessWidget {
  const _TooltipEntry({required this.entry});

  final HabitHeatmapEntry entry;

  Color _percentColor(AppColorTokens colors) => switch (entry.status) {
    HabitDayStatus.completed => colors.primary,
    HabitDayStatus.partial => colors.textPrimary,
    HabitDayStatus.missed => colors.destructive,
    HabitDayStatus.rest || HabitDayStatus.upcoming => colors.textQuiet,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        HabitStatusIcon(
          status: entry.status,
          progress: entry.progress,
          size: AppSizes.s16,
          strokeWidth: AppSizes.s2,
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmallSemiBold.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                entry.detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionMediumSmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Text(
          entry.percentLabel,
          style: AppTypography.bodySmallBoldTight.copyWith(
            color: _percentColor(colors),
          ),
        ),
      ],
    );
  }
}
