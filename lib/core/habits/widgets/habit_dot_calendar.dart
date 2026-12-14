import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/core/habits/models/habit_period.dart';
import 'package:floww/core/habits/models/habits_view_data.dart';
import 'package:floww/core/habits/widgets/habit_dot.dart';
import 'package:floww/core/habits/widgets/habit_heatmap_tooltip.dart';

class HabitDotCalendar extends StatefulWidget {
  const HabitDotCalendar({super.key, required this.data});

  final HabitDotCalendarData data;

  @override
  State<HabitDotCalendar> createState() => _HabitDotCalendarState();
}

class _HabitDotCalendarState extends State<HabitDotCalendar> {
  final OverlayPortalController _portal = OverlayPortalController();
  final GlobalKey _gridKey = GlobalKey();
  ScrollPosition? _scroll;
  Timer? _hideTimer;
  HabitHeatmapCell? _active;
  Rect _anchor = Rect.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (identical(scroll, _scroll)) return;
    _scroll?.removeListener(_hide);
    _scroll = scroll?..addListener(_hide);
  }

  @override
  void didUpdateWidget(HabitDotCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.data, widget.data)) _hide();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_hide);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _showAt(Offset globalPosition, {bool sticky = false}) {
    final box = _gridKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final result = BoxHitTestResult();
    box.hitTest(result, position: box.globalToLocal(globalPosition));
    for (final entry in result.path) {
      final target = entry.target;
      if (target is! RenderMetaData) continue;
      final cell = target.metaData;
      if (cell is! HabitHeatmapCell) continue;
      _hideTimer?.cancel();
      if (sticky) _hideTimer = Timer(AppMotion.notice, _hide);
      if (identical(cell, _active)) return;
      HapticManager.soft();
      setState(() {
        _active = cell;
        _anchor = target.localToGlobal(Offset.zero) & target.size;
      });
      _portal.show();
      return;
    }
  }

  void _hide() {
    _hideTimer?.cancel();
    if (_active == null || !mounted) return;
    setState(() => _active = null);
    _portal.hide();
  }

  Map<Type, GestureRecognizerFactory> get _gestures => {
    TapGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (recognizer) {
            recognizer.onTapUp = (details) {
              _showAt(details.globalPosition, sticky: true);
            };
          },
        ),
    LongPressGestureRecognizer:
        GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(duration: AppMotion.scrubHold),
          (recognizer) {
            recognizer
              ..onLongPressStart = (details) {
                _showAt(details.globalPosition);
              }
              ..onLongPressMoveUpdate = (details) {
                _showAt(details.globalPosition);
              }
              ..onLongPressEnd = (_) {
                _hide();
              }
              ..onLongPressCancel = _hide;
          },
        ),
  };

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final active = _active;

    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => active == null
          ? const SizedBox.shrink()
          : HabitHeatmapTooltipOverlay(anchor: _anchor, cell: active),
      child: TapRegion(
        onTapOutside: (_) => _hide(),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          gestures: _gestures,
          child: KeyedSubtree(
            key: _gridKey,
            child: data.period == HabitPeriod.year
                ? _YearGrid(months: data.months, activeDate: active?.date)
                : _DayGrid(
                    weekdayLabels: data.weekdayLabels,
                    days: data.days,
                    activeDate: active?.date,
                  ),
          ),
        ),
      ),
    );
  }
}

class _DayGrid extends StatelessWidget {
  const _DayGrid({
    required this.weekdayLabels,
    required this.days,
    required this.activeDate,
  });

  static const double _gap = AppSpacing.md;

  final List<String> weekdayLabels;
  final List<HabitHeatmapCell?> days;
  final DateTime? activeDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final rows = (days.length / DateTime.daysPerWeek).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var index = 0; index < weekdayLabels.length; index++) ...[
              if (index > 0) const SizedBox(width: _gap),
              Expanded(
                child: Text(
                  weekdayLabels[index],
                  textAlign: TextAlign.center,
                  style: AppTypography.captionSemiBold.copyWith(
                    color: index >= DateTime.daysPerWeek - 2
                        ? colors.textFaint
                        : colors.textSubtle,
                  ),
                ),
              ),
            ],
          ],
        ),
        SizedBox(height: AppSpacing.md),
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++) ...[
                if (column > 0) const SizedBox(width: _gap),
                Expanded(
                  child: _DotCell(
                    cell: _cellAt(row * DateTime.daysPerWeek + column),
                    activeDate: activeDate,
                    showsLabel: true,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  HabitHeatmapCell? _cellAt(int index) =>
      index < days.length ? days[index] : null;
}

class _YearGrid extends StatelessWidget {
  const _YearGrid({required this.months, required this.activeDate});

  static const int _columns = 3;

  final List<HabitDotMonth> months;
  final DateTime? activeDate;

  @override
  Widget build(BuildContext context) {
    final rows = (months.length / _columns).ceil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var row = 0; row < rows; row++) ...[
          if (row > 0) SizedBox(height: AppSpacing.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var column = 0; column < _columns; column++) ...[
                if (column > 0) SizedBox(width: AppSpacing.xl),
                Expanded(
                  child: row * _columns + column < months.length
                      ? _MiniMonth(
                          month: months[row * _columns + column],
                          activeDate: activeDate,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _MiniMonth extends StatelessWidget {
  const _MiniMonth({required this.month, required this.activeDate});

  static const double _gap = AppSizes.s3;
  static const int _rows = 6;

  final HabitDotMonth month;
  final DateTime? activeDate;

  @override
  Widget build(BuildContext context) {
    final days = month.days;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          month.label,
          style: AppTypography.captionSemiBold.copyWith(
            color: context.colors.textSubtle,
          ),
        ),
        SizedBox(height: AppSpacing.sm),
        for (var row = 0; row < _rows; row++) ...[
          if (row > 0) const SizedBox(height: _gap),
          Row(
            children: [
              for (var column = 0; column < DateTime.daysPerWeek; column++) ...[
                if (column > 0) const SizedBox(width: _gap),
                Expanded(
                  child: _DotCell(
                    cell: row * DateTime.daysPerWeek + column < days.length
                        ? days[row * DateTime.daysPerWeek + column]
                        : null,
                    activeDate: activeDate,
                    showsLabel: false,
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _DotCell extends StatelessWidget {
  const _DotCell({
    required this.cell,
    required this.activeDate,
    required this.showsLabel,
  });

  final HabitHeatmapCell? cell;
  final DateTime? activeDate;
  final bool showsLabel;

  @override
  Widget build(BuildContext context) {
    final cell = this.cell;
    if (cell == null) return const AspectRatio(aspectRatio: 1);
    final activeDate = this.activeDate;
    final dot = AspectRatio(
      aspectRatio: 1,
      child: HabitDot(
        status: cell.status,
        level: cell.level,
        label: showsLabel ? cell.dayLabel : null,
        isToday: cell.isToday,
        isSelected:
            activeDate != null && AppDateUtils.isSameDay(cell.date, activeDate),
        ringWidth: showsLabel ? AppSizes.s2 : AppSizes.s1,
      ),
    );
    if (!cell.isTracked) return dot;

    return MetaData(
      metaData: cell,
      behavior: HitTestBehavior.opaque,
      child: dot,
    );
  }
}
