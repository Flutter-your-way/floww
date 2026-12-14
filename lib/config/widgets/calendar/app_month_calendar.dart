import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/constants/app_motion.dart';
import 'package:floww/config/constants/app_opacity.dart';
import 'package:floww/config/constants/app_sizes.dart';
import 'package:floww/config/constants/app_spacing.dart';
import 'package:floww/config/theme/app_shapes.dart';
import 'package:floww/config/theme/app_theme_tokens.dart';
import 'package:floww/config/theme/app_typography.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/utils/haptics/haptic_manager.dart';
import 'package:floww/config/widgets/animations/press_scale.dart';
import 'package:floww/config/widgets/buttons/custom_buttons/circular_header_button.dart';
import 'package:floww/config/widgets/images/app_glyph.dart';

class AppMonthCalendar extends StatefulWidget {
  const AppMonthCalendar({
    super.key,
    required this.month,
    required this.selected,
    required this.firstDate,
    required this.lastDate,
    required this.onSelected,
    required this.onMonthChanged,
    this.firstActiveYear,
  });

  static const String todayLabel = 'Today';

  final DateTime month;
  final DateTime selected;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;
  final ValueChanged<DateTime> onMonthChanged;
  final int? firstActiveYear;

  @override
  State<AppMonthCalendar> createState() => _AppMonthCalendarState();
}

class _AppMonthCalendarState extends State<AppMonthCalendar> {
  static const double _weekdayHeight = AppSizes.s32;
  static const int _farJump = 2;

  _CalendarView _view = _CalendarView.days;
  bool _isSyncing = false;

  late final PageController _pager = PageController(
    initialPage: _indexOf(widget.month),
  );

  DateTime get month => widget.month;

  DateTime get selected => widget.selected;

  DateTime get _first => AppDateUtils.dateOnly(widget.firstDate);

  DateTime get _last => AppDateUtils.dateOnly(widget.lastDate);

  bool get _isPicking => _view != _CalendarView.days;

  bool get _hasYearChoice => _first.year != _last.year;

  bool get _hasMonthChoice => _maxIndex > 0;

  int get _pageCount => _indexOf(_last) + 1;

  int _indexOf(DateTime date) {
    final first = AppDateUtils.dateOnly(widget.firstDate);
    final index =
        (date.year - first.year) * DateTime.monthsPerYear +
        date.month -
        first.month;
    return index.clamp(0, _maxIndex);
  }

  int get _maxIndex {
    final first = AppDateUtils.dateOnly(widget.firstDate);
    final last = AppDateUtils.dateOnly(widget.lastDate);
    return (last.year - first.year) * DateTime.monthsPerYear +
        last.month -
        first.month;
  }

  DateTime _monthAt(int index) => DateTime(_first.year, _first.month + index);

  int get _currentPage =>
      _pager.hasClients ? (_pager.page ?? 0).round() : _indexOf(month);

  @override
  void didUpdateWidget(AppMonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isPicking) return;
    _syncPager();
  }

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  void _syncPager() {
    if (!_pager.hasClients) return;
    final target = _indexOf(month);
    final current = _currentPage;
    if (target == current) return;
    _isSyncing = true;
    if ((target - current).abs() > _farJump) {
      _pager.jumpToPage(target + (target > current ? -1 : 1));
    }
    _pager
        .animateToPage(
          target,
          duration: AppMotion.expand,
          curve: AppMotion.expandCurve,
        )
        .whenComplete(() => _isSyncing = false);
  }

  void _onPageChanged(int index) {
    if (_isSyncing) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportPage(index);
      });
      return;
    }
    _reportPage(index);
  }

  void _reportPage(int index) {
    if (_isSyncing) return;
    final next = _monthAt(index);
    if (next.year == month.year && next.month == month.month) return;
    HapticManager.selection();
    widget.onMonthChanged(next);
  }

  void _toggleView(_CalendarView view) {
    HapticManager.light();
    setState(() => _view = _view == view ? _CalendarView.days : view);
    if (!_isPicking) _syncPager();
  }

  void _closePicker() {
    setState(() => _view = _CalendarView.days);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncPager();
    });
  }

  DateTime _clampMonth(DateTime target) {
    final firstMonth = DateTime(_first.year, _first.month);
    final lastMonth = DateTime(_last.year, _last.month);
    return target.isBefore(firstMonth)
        ? firstMonth
        : target.isAfter(lastMonth)
        ? lastMonth
        : target;
  }

  void _pickYear(int year) {
    widget.onMonthChanged(_clampMonth(DateTime(year, month.month)));
    _closePicker();
  }

  void _pickMonth(int monthOfYear) {
    widget.onMonthChanged(_clampMonth(DateTime(month.year, monthOfYear)));
    _closePicker();
  }

  bool _isMonthInRange(DateTime start) {
    final end = DateTime(start.year, start.month + 1, 0);
    return !end.isBefore(_first) && !start.isAfter(_last);
  }

  bool _isInRange(DateTime date) =>
      !date.isBefore(_first) && !date.isAfter(_last);

  bool _canShift(int delta) {
    final target = _indexOf(month) + delta;
    return target >= 0 && target < _pageCount;
  }

  void _shift(int delta) {
    if (!_canShift(delta)) return;
    HapticManager.light();
    _pager.animateToPage(
      _currentPage + delta,
      duration: AppMotion.expand,
      curve: AppMotion.expandCurve,
    );
  }

  void _jumpToToday() {
    final today = AppDateUtils.dateOnly(DateTime.now());
    HapticManager.light();
    widget.onMonthChanged(DateTime(today.year, today.month));
    widget.onSelected(today);
  }

  int _rowsOf(int index) {
    const week = DateTime.daysPerWeek;
    final shown = _monthAt(index);
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading =
        (DateTime(shown.year, shown.month).weekday % week - first) % week;
    final days = DateUtils.getDaysInMonth(shown.year, shown.month);
    return ((leading + days) / week).ceil();
  }

  double _gridHeight(double cell) {
    final page = _pager.hasClients && _pager.position.haveDimensions
        ? _pager.page ?? _indexOf(month).toDouble()
        : _indexOf(month).toDouble();
    final lower = page.floor().clamp(0, _maxIndex);
    final upper = page.ceil().clamp(0, _maxIndex);
    final t = page - page.floor();
    final rows = _rowsOf(lower) + (_rowsOf(upper) - _rowsOf(lower)) * t;
    return rows * cell;
  }

  @override
  Widget build(BuildContext context) {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final showsToday =
        !_isPicking &&
        _isInRange(today) &&
        (!AppDateUtils.isSameDay(selected, today) ||
            month.year != today.year ||
            month.month != today.month);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CalendarHeader(
          month: month,
          view: _view,
          onMonthTap: _hasMonthChoice
              ? () => _toggleView(_CalendarView.months)
              : null,
          onYearTap: _hasYearChoice
              ? () => _toggleView(_CalendarView.years)
              : null,
          onPrevious: !_isPicking && _canShift(-1) ? () => _shift(-1) : null,
          onNext: !_isPicking && _canShift(1) ? () => _shift(1) : null,
          onToday: showsToday ? _jumpToToday : null,
        ),
        SizedBox(height: AppSpacing.xl),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: AppShapes.decoration(
            color: context.colors.surfaceTranslucent,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(
              color: context.colors.borderSubtle,
              width: AppSizes.s1,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cell = constraints.maxWidth / DateTime.daysPerWeek;
              return Stack(
                children: [
                  IgnorePointer(
                    ignoring: _isPicking,
                    child: AnimatedOpacity(
                      duration: AppMotion.expand,
                      curve: AppMotion.expandCurve,
                      opacity: _isPicking ? 0 : 1,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _WeekdayRow(height: _weekdayHeight),
                          SizedBox(height: AppSpacing.xs),
                          AnimatedBuilder(
                            animation: _pager,
                            builder: (context, child) => SizedBox(
                              height: _gridHeight(cell),
                              child: child,
                            ),
                            child: PageView.builder(
                              controller: _pager,
                              itemCount: _pageCount,
                              onPageChanged: _onPageChanged,
                              itemBuilder: (context, index) => Align(
                                alignment: Alignment.topCenter,
                                child: OverflowBox(
                                  alignment: Alignment.topCenter,
                                  maxHeight: double.infinity,
                                  child: _MonthGrid(
                                    month: _monthAt(index),
                                    selected: selected,
                                    today: today,
                                    isInRange: _isInRange,
                                    onSelected: widget.onSelected,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: AppMotion.expand,
                      switchInCurve: AppMotion.expandCurve,
                      switchOutCurve: AppMotion.collapseCurve,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(
                            begin: AppMotion.tooltipStartScale,
                            end: 1,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: switch (_view) {
                        _CalendarView.days => const SizedBox.shrink(
                          key: ValueKey(_CalendarView.days),
                        ),
                        _CalendarView.months => _MonthPicker(
                          key: const ValueKey(_CalendarView.months),
                          shown: month,
                          isMonthInRange: _isMonthInRange,
                          onSelected: _pickMonth,
                        ),
                        _CalendarView.years => _YearGrid(
                          key: const ValueKey(_CalendarView.years),
                          firstYear: _first.year,
                          lastYear: _last.year,
                          firstActiveYear: widget.firstActiveYear,
                          selectedYear: month.year,
                          currentYear: today.year,
                          onSelected: _pickYear,
                        ),
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

enum _CalendarView { days, months, years }

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.month,
    required this.view,
    this.onMonthTap,
    this.onYearTap,
    this.onPrevious,
    this.onNext,
    this.onToday,
  });

  final DateTime month;
  final _CalendarView view;
  final VoidCallback? onMonthTap;
  final VoidCallback? onYearTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onToday = this.onToday;

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CalendarTitlePart(
                    label: AppDateUtils.monthName(month),
                    isActive: view == _CalendarView.months,
                    onTap: onMonthTap,
                  ),
                  SizedBox(width: AppSpacing.xs),
                  _CalendarTitlePart(
                    label: '${month.year}',
                    isActive: view == _CalendarView.years,
                    onTap: onYearTap,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onToday != null) ...[
          _TodayChip(onTap: onToday),
          SizedBox(width: AppSpacing.md),
        ],
        CircularHeaderButton(
          icon: AppIcons.chevronLeft,
          size: AppSizes.s36,
          iconSize: AppIconSizes.xs,
          backgroundColor: colors.backgroundElevated,
          borderColor: colors.borderSubtle,
          onPressed: onPrevious,
        ),
        SizedBox(width: AppSpacing.md),
        CircularHeaderButton(
          icon: AppIcons.chevronRight,
          size: AppSizes.s36,
          iconSize: AppIconSizes.xs,
          backgroundColor: colors.backgroundElevated,
          borderColor: colors.borderSubtle,
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _CalendarTitlePart extends StatelessWidget {
  const _CalendarTitlePart({
    required this.label,
    required this.isActive,
    this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onTap = this.onTap;
    final color = isActive ? colors.primary : colors.textPrimary;

    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.press,
        curve: AppMotion.expandCurve,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: AppShapes.decoration(
          color: isActive ? colors.tint : colors.backgroundElevated,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: BorderSide(
            color: isActive ? colors.borderAccent : colors.borderSubtle,
            width: AppSizes.s1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppMotion.expand,
              transitionBuilder: (child, animation) =>
                  FadeTransition(opacity: animation, child: child),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerLeft,
                children: [...previous, ?current],
              ),
              child: Text(
                label,
                key: ValueKey(label),
                maxLines: 1,
                style: AppTypography.bodyLargeSemiBold.copyWith(color: color),
              ),
            ),
            if (onTap != null) ...[
              SizedBox(width: AppSpacing.xs),
              AnimatedRotation(
                turns: isActive ? AppMotion.halfTurn : 0,
                duration: AppMotion.expand,
                curve: AppMotion.expandCurve,
                child: AppGlyph(
                  AppIcons.chevronDown,
                  size: AppIconSizes.xs,
                  color: isActive ? colors.primary : colors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MonthPicker extends StatelessWidget {
  const _MonthPicker({
    super.key,
    required this.shown,
    required this.isMonthInRange,
    required this.onSelected,
  });

  static const int columns = 3;

  final DateTime shown;
  final bool Function(DateTime) isMonthInRange;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const rows = DateTime.monthsPerYear ~/ columns;
    return Column(
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var column = 0; column < columns; column++)
                  Expanded(child: _cell(row * columns + column + 1, now)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(int monthOfYear, DateTime now) {
    final date = DateTime(shown.year, monthOfYear);
    final enabled = isMonthInRange(date);
    return _PickerCell(
      label: AppDateUtils.shortMonth(date),
      isSelected: monthOfYear == shown.month,
      isCurrent: shown.year == now.year && monthOfYear == now.month,
      isEnabled: enabled,
      onTap: enabled ? () => onSelected(monthOfYear) : null,
    );
  }
}

class _YearGrid extends StatefulWidget {
  const _YearGrid({
    super.key,
    required this.firstYear,
    required this.lastYear,
    required this.selectedYear,
    required this.currentYear,
    required this.onSelected,
    this.firstActiveYear,
  });

  static const int columns = 3;
  static const int rows = 4;

  final int firstYear;
  final int lastYear;
  final int? firstActiveYear;
  final int selectedYear;
  final int currentYear;
  final ValueChanged<int> onSelected;

  @override
  State<_YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<_YearGrid> {
  ScrollController? _controller;

  int get _count => widget.lastYear - widget.firstYear + 1;

  int get _rangeRows => (_count / _YearGrid.columns).ceil();

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        const fitting = _YearGrid.rows;
        final scrolls = _rangeRows > fitting;
        final rows = scrolls ? _rangeRows : fitting;
        final padding = scrolls ? 0 : (rows * _YearGrid.columns - _count) ~/ 2;
        final displayFirst = widget.firstYear - padding;
        final rowHeight = height / fitting;
        final controller = _controller ??= ScrollController(
          initialScrollOffset: _initialOffset(
            displayFirst,
            rows,
            rowHeight,
            height,
          ),
        );
        return ListView.builder(
          controller: controller,
          physics: scrolls
              ? const BouncingScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemExtent: rowHeight,
          itemCount: rows,
          itemBuilder: (context, row) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < _YearGrid.columns; column++)
                Expanded(
                  child: _yearCell(
                    displayFirst + row * _YearGrid.columns + column,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  double _initialOffset(
    int displayFirst,
    int rows,
    double rowHeight,
    double viewport,
  ) {
    final row = (widget.selectedYear - displayFirst) ~/ _YearGrid.columns;
    final centered = row * rowHeight - (viewport - rowHeight) / 2;
    final max = rows * rowHeight - viewport;
    if (max <= 0) return 0;
    return centered.clamp(0.0, max);
  }

  Widget _yearCell(int year) {
    final firstActive = widget.firstActiveYear ?? widget.firstYear;
    final enabled =
        year >= widget.firstYear &&
        year >= firstActive &&
        year <= widget.lastYear;
    return _PickerCell(
      label: '$year',
      isSelected: year == widget.selectedYear,
      isCurrent: enabled && year == widget.currentYear,
      isEnabled: enabled,
      onTap: enabled ? () => widget.onSelected(year) : null,
    );
  }
}

class _PickerCell extends StatelessWidget {
  const _PickerCell({
    required this.label,
    required this.isSelected,
    required this.isCurrent,
    required this.isEnabled,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCurrent;
  final bool isEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMarked = isCurrent && !isSelected;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      child: PressScale(
        haptic: onTap != null,
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.press,
          curve: AppMotion.expandCurve,
          alignment: Alignment.center,
          decoration: AppShapes.decoration(
            color: isSelected
                ? colors.primary
                : isMarked
                ? colors.tint
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: isMarked
                ? BorderSide(color: colors.borderAccent, width: AppSizes.s1)
                : BorderSide.none,
            shadows: isSelected
                ? [
                    BoxShadow(
                      color: colors.primary.withValues(
                        alpha: AppOpacity.buttonGlowStrong,
                      ),
                      blurRadius: AppSizes.s12,
                      offset: const Offset(0, AppSizes.s4),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style:
                (isSelected || isMarked
                        ? AppTypography.bodyMediumBold
                        : AppTypography.bodyMediumMedium)
                    .copyWith(
                      color: isSelected
                          ? colors.backgroundPrimary
                          : !isEnabled
                          ? colors.textTertiary
                          : isMarked
                          ? colors.primary
                          : colors.textPrimary,
                    ),
          ),
        ),
      ),
    );
  }
}

class _TodayChip extends StatelessWidget {
  const _TodayChip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return PressScale(
      onTap: onTap,
      child: Container(
        height: AppSizes.s36,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: AppShapes.decoration(
          color: colors.tint,
          borderRadius: BorderRadius.circular(AppRadius.full),
          side: BorderSide(color: colors.borderAccent, width: AppSizes.s1),
        ),
        child: Text(
          AppMonthCalendar.todayLabel,
          style: AppTypography.captionSemiBold.copyWith(color: colors.primary),
        ),
      ),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final first = localizations.firstDayOfWeekIndex;
    final labels = localizations.narrowWeekdays;

    return Row(
      children: [
        for (var i = 0; i < DateTime.daysPerWeek; i++)
          Expanded(
            child: SizedBox(
              height: height,
              child: Center(
                child: Text(
                  labels[(first + i) % DateTime.daysPerWeek],
                  style: AppTypography.captionSemiBold.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.today,
    required this.isInRange,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime) isInRange;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    const week = DateTime.daysPerWeek;
    final first = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading =
        (DateTime(month.year, month.month).weekday % week - first) % week;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final rows = ((leading + days) / week).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < rows; row++)
          Row(
            children: [
              for (var column = 0; column < week; column++)
                Expanded(
                  child: _cellAt(row * week + column - leading + 1, days),
                ),
            ],
          ),
      ],
    );
  }

  Widget _cellAt(int day, int days) {
    if (day < 1 || day > days) return const AspectRatio(aspectRatio: 1);
    final date = DateTime(month.year, month.month, day);
    final isEnabled = isInRange(date);
    return _DayCell(
      day: day,
      isSelected: AppDateUtils.isSameDay(date, selected),
      isToday: AppDateUtils.isSameDay(date, today),
      isEnabled: isEnabled,
      onTap: isEnabled ? () => onSelected(date) : null,
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isEnabled,
    this.onTap,
  });

  final int day;
  final bool isSelected;
  final bool isToday;
  final bool isEnabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isMarkedToday = isToday && !isSelected;
    final textColor = isSelected
        ? colors.backgroundPrimary
        : !isEnabled
        ? colors.textTertiary
        : isMarkedToday
        ? colors.primary
        : colors.textPrimary;

    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xxs),
        child: PressScale(
          haptic: onTap != null,
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.press,
            curve: AppMotion.expandCurve,
            decoration: AppShapes.decoration(
              color: isSelected
                  ? colors.primary
                  : isMarkedToday
                  ? colors.tint
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: isMarkedToday
                  ? BorderSide(color: colors.borderAccent, width: AppSizes.s1)
                  : BorderSide.none,
              shadows: isSelected
                  ? [
                      BoxShadow(
                        color: colors.primary.withValues(
                          alpha: AppOpacity.buttonGlowStrong,
                        ),
                        blurRadius: AppSizes.s12,
                        offset: const Offset(0, AppSizes.s4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$day',
                  style:
                      (isSelected || isMarkedToday
                              ? AppTypography.bodyMediumBold
                              : AppTypography.bodyMediumMedium)
                          .copyWith(color: textColor),
                ),
                if (isToday && isSelected) ...[
                  SizedBox(height: AppSpacing.xxs),
                  Container(
                    width: AppSizes.s4,
                    height: AppSizes.s4,
                    decoration: BoxDecoration(
                      color: colors.backgroundPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
