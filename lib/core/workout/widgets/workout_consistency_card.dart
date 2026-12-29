import 'package:flutter/material.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/app_card_swap.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/cards/app_card.dart';
import 'package:floww/config/widgets/cards/tip_card.dart';
import 'package:floww/config/widgets/headers/section_label.dart';
import 'package:floww/config/widgets/progress/app_progress_bar.dart';
import 'package:floww/core/workout/models/workout_view_data.dart';
import 'package:floww/core/workout/widgets/workout_day_marker.dart';
import 'package:floww/core/workout/widgets/workout_missed_reply.dart';
import 'package:floww/core/workout/widgets/workout_streak_band_painter.dart';
import 'package:floww/core/workout/widgets/workout_streak_flame.dart';
import 'package:floww/core/workout/widgets/workout_tone_color.dart';

class WorkoutConsistencyCard extends StatefulWidget {
  const WorkoutConsistencyCard({
    super.key,
    required this.consistency,
    this.onOpenMissed,
    this.onCatchUp,
    this.isCatchingUp = false,
  });

  final WorkoutConsistencyItem consistency;
  final ValueChanged<MissedWorkoutItem>? onOpenMissed;
  final ValueChanged<MissedWorkoutItem>? onCatchUp;
  final bool isCatchingUp;

  @override
  State<WorkoutConsistencyCard> createState() => _WorkoutConsistencyCardState();
}

class _WorkoutConsistencyCardState extends State<WorkoutConsistencyCard> {
  final GlobalKey _replyKey = GlobalKey();
  DateTime? _selectedDate;
  bool _isDismissed = false;

  void _toggle(MissedWorkoutItem missed) {
    HapticManager.selection();
    if (_selectedDate == missed.date) return _dismiss();
    setState(() {
      _selectedDate = missed.date;
      _isDismissed = false;
    });
    _revealReply();
  }

  void _close() {
    HapticManager.selection();
    _dismiss();
  }

  void _dismiss() => setState(() {
    _selectedDate = null;
    _isDismissed = true;
  });

  Future<void> _revealReply() async {
    await Future<void>.delayed(AppMotion.cardSwap);
    if (!mounted || _selectedDate == null) return;
    final box = _replyKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    box.showOnScreen(
      rect: Offset.zero & (box.size + const Offset(0, AppSizes.s96)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.expandSoft,
      curve: AppMotion.cardSwapCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final consistency = widget.consistency;
    final onOpenMissed = widget.onOpenMissed;
    final onCatchUp = widget.onCatchUp;
    final missedItems = [for (final day in consistency.days) ?day.missed];
    final selected = missedItems
        .where((missed) => missed.date == _selectedDate)
        .firstOrNull;
    final colors = context.colors;
    final progress = consistency.progress;
    final insight = consistency.insight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xl2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionLabel(label: consistency.periodLabel),
              SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    consistency.headline,
                    style: AppTypography.bodyXXLargeBold.copyWith(
                      color: colors.primaryAlt,
                    ),
                  ),
                  SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                      child: Text(
                        consistency.caption,
                        style: AppTypography.bodySmallRegularTight.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (progress != null) ...[
                SizedBox(height: AppSpacing.md),
                AppProgressBar(
                  progress: progress,
                  trackColor: colors.backgroundSurface,
                  animated: true,
                  animationDelay: AppMotion.tabSwitch,
                ),
              ],
              SizedBox(height: AppSpacing.xl2),
              Row(
                children: [
                  for (final stat in consistency.stats)
                    Expanded(child: _ConsistencyStat(stat: stat)),
                ],
              ),
              SizedBox(height: AppSpacing.xl2),
              _ConsistencyGrid(
                weekdayLabels: consistency.weekdayLabels,
                days: consistency.days,
                selectedDate: selected?.date,
                onTapMissed: _toggle,
              ),
              SizedBox(height: AppSpacing.xl),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xl,
                  children: [
                    for (final mark in consistency.legend)
                      _LegendEntry(
                        label: mark.label,
                        swatch: WorkoutDayMarker(
                          mark: mark,
                          size: AppSizes.s12,
                        ),
                      ),
                    if (consistency.days.any((day) => day.link.isJoined))
                      const _LegendEntry(
                        label: 'Streak',
                        swatch: _StreakSwatch(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AppCardSwap(
          key: _replyKey,
          child: selected != null
              ? Padding(
                  key: ValueKey((selected.date, selected.advice)),
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: WorkoutMissedReply(
                    missed: selected,
                    isCatchingUp: widget.isCatchingUp,
                    onClose: _close,
                    onOpen: onOpenMissed == null
                        ? null
                        : () => onOpenMissed(selected),
                    onCatchUp: onCatchUp == null
                        ? null
                        : () => onCatchUp(selected),
                  ),
                )
              : insight != null && !_isDismissed
              ? Padding(
                  key: ValueKey(insight),
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: PressScale(
                    onTap: missedItems.isEmpty
                        ? null
                        : () => _toggle(missedItems.last),
                    child: TipCard.note(title: insight),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _ConsistencyStat extends StatelessWidget {
  const _ConsistencyStat({required this.stat});

  final WorkoutConsistencyStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Text(
              stat.value,
              style: AppTypography.bodyXLargeBold.copyWith(
                color: stat.tone.resolve(context),
              ),
            ),
            if (stat.isBurning) const WorkoutStreakFlame(size: AppSizes.s24),
          ],
        ),
        SizedBox(height: AppSpacing.xxs),
        Text(
          stat.label,
          style: AppTypography.labelSmallMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ConsistencyGrid extends StatelessWidget {
  const _ConsistencyGrid({
    required this.weekdayLabels,
    required this.days,
    required this.selectedDate,
    required this.onTapMissed,
  });

  final List<String> weekdayLabels;
  final List<WorkoutDayMarkItem> days;
  final DateTime? selectedDate;
  final ValueChanged<MissedWorkoutItem> onTapMissed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final weeks = (days.length / DateTime.daysPerWeek).ceil();
    final todayIndex = days.indexWhere((day) => day.isToday);
    final todayColumn = todayIndex % DateTime.daysPerWeek;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < weekdayLabels.length; i++)
              Expanded(
                child: Text(
                  weekdayLabels[i],
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmallMedium.copyWith(
                    color: todayIndex >= 0 && i == todayColumn
                        ? colors.textPrimary
                        : colors.textMuted,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.streakSweep,
          curve: AppMotion.streakSweepCurve,
          builder: (context, sweep, child) => Column(
            spacing: AppSpacing.sm,
            children: [
              for (var week = 0; week < weeks; week++)
                _ConsistencyWeek(
                  days: days
                      .skip(week * DateTime.daysPerWeek)
                      .take(DateTime.daysPerWeek)
                      .toList(),
                  sweep: (sweep * weeks - week).clamp(0.0, 1.0),
                  selectedDate: selectedDate,
                  onTapMissed: onTapMissed,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ConsistencyWeek extends StatelessWidget {
  const _ConsistencyWeek({
    required this.days,
    required this.sweep,
    required this.selectedDate,
    required this.onTapMissed,
  });

  final List<WorkoutDayMarkItem> days;
  final double sweep;
  final DateTime? selectedDate;
  final ValueChanged<MissedWorkoutItem> onTapMissed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CustomPaint(
      painter: WorkoutStreakBandPainter(
        links: [for (final day in days) day.link],
        sweep: sweep,
        coolColor: colors.primary.withValues(alpha: AppOpacity.softGlow),
        hotColor: colors.primary.withValues(alpha: AppOpacity.barGlow),
      ),
      child: SizedBox(
        height: AppSizes.s40,
        child: Row(
          children: [
            for (final day in days)
              Expanded(
                child: _ConsistencyDay(
                  day: day,
                  isSelected:
                      selectedDate != null && day.missed?.date == selectedDate,
                  onTapMissed: onTapMissed,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ConsistencyDay extends StatelessWidget {
  const _ConsistencyDay({
    required this.day,
    required this.isSelected,
    required this.onTapMissed,
  });

  final WorkoutDayMarkItem day;
  final bool isSelected;
  final ValueChanged<MissedWorkoutItem> onTapMissed;

  @override
  Widget build(BuildContext context) {
    final missed = day.missed;
    final marker = Center(
      child: WorkoutDayMarker(
        mark: day.mark,
        label: day.label,
        isToday: day.isToday,
        isInStreak: day.link.isCurrent,
        isSelected: isSelected,
      ),
    );
    if (missed == null) return marker;
    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Missed ${missed.name}, ${missed.dateLabel}',
      excludeSemantics: true,
      onTap: () => onTapMissed(missed),
      child: PressScale(onTap: () => onTapMissed(missed), child: marker),
    );
  }
}

class _LegendEntry extends StatelessWidget {
  const _LegendEntry({required this.label, required this.swatch});

  final String label;
  final Widget swatch;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: AppTypography.labelSmallMedium.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _StreakSwatch extends StatelessWidget {
  const _StreakSwatch();

  @override
  Widget build(BuildContext context) {
    final color = context.colors.primary;

    return Container(
      width: AppSizes.s24,
      height: AppSizes.s12,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.full),
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: AppOpacity.softGlow),
            color.withValues(alpha: AppOpacity.barGlow),
          ],
        ),
      ),
    );
  }
}
