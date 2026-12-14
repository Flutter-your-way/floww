import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'package:floww/config/constants/app_icons.dart';
import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/config/widgets/charts/app_line_chart_point_label.dart';
import 'package:floww/core/health/models/health_metric_icon.dart';
import 'package:floww/core/health/models/health_metric_kind.dart';
import 'package:floww/core/health/models/health_metric_reading.dart';
import 'package:floww/core/health/models/health_vitals.dart';

class HealthMetricHistoryRow {
  const HealthMetricHistoryRow({
    required this.dateLabel,
    required this.valueLabel,
    required this.progress,
    required this.isLatest,
  });

  final String dateLabel;
  final String valueLabel;
  final double progress;
  final bool isLatest;
}

class HealthMetricInsight {
  const HealthMetricInsight({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class HealthMetricDetailViewModel extends ChangeNotifier {
  HealthMetricDetailViewModel({
    required this.kind,
    required HealthVitals vitals,
    required this.sourceName,
  }) : _reading = vitals.readingOf(kind),
       _range = HealthMetricRange.month;

  static const int _minAxisGaps = 3;
  static const int _maxAxisGaps = 4;
  static const int _dateLabelCount = 4;
  static const int _maxDotCount = 31;
  static const int _collapsedHistoryCount = 7;
  static const int _baselineDays = 30;
  static const int _minBaselineCount = 2;
  static const double _axisPadding = 0.08;
  static const double _stepGrowth = 1.01;
  static const double _epsilon = 1e-9;
  static const double _inLineShare = 0.02;
  static const double _minBarProgress = 0.04;
  static const List<double> _stepMultipliers = [1, 2, 5, 10];
  static const List<double> _durationSteps = [0.25, 0.5, 1, 2, 3, 4, 6, 12];
  static const String _empty = '--';

  final HealthMetricKind kind;
  final String sourceName;

  HealthMetricReading? _reading;
  HealthMetricRange _range;
  bool _isHistoryExpanded = false;

  void updateVitals(HealthVitals vitals) {
    final next = vitals.readingOf(kind);
    if (identical(next, _reading)) return;
    _reading = next;
    notifyListeners();
  }

  void selectRange(HealthMetricRange range) {
    if (range == _range) return;
    _range = range;
    _isHistoryExpanded = false;
    notifyListeners();
  }

  void toggleHistory() {
    _isHistoryExpanded = !_isHistoryExpanded;
    notifyListeners();
  }

  String get title => kind.title;

  IconData get icon => kind.icon;

  String get unit => kind.unit;

  String get about => kind.about;

  String get aboutTitle => 'About ${kind.label}';

  String get chartTitle => 'Trend';

  String get historyTitle => 'History';

  String get historyCaption => 'Last ${_range.days} days';

  String get averageLabel => 'Average';

  String get lowestLabel => 'Lowest';

  String get highestLabel => 'Highest';

  String get referenceLabel => 'Avg';

  String get recommendedLabel => 'Recommended';

  String get sourceLabel => 'From $sourceName';

  String get showLessLabel => 'Show less';

  String get emptyTitle => 'No ${kind.label} readings yet';

  String get emptyMessage =>
      'Once $sourceName records ${kind.label}, your graph and history will '
      'appear here.';

  String get emptyRangeMessage =>
      'Not enough readings in this range to draw a graph.';

  bool get hasReading => _reading != null;

  List<HealthMetricRange> get ranges => kind.ranges;

  HealthMetricRange get range => _range;

  String rangeLabelOf(HealthMetricRange range) => range.label;

  String get latestValueLabel {
    final reading = _reading;
    return reading == null ? _empty : kind.format(reading.value);
  }

  String get latestDateLabel {
    final reading = _reading;
    if (reading == null) return '';
    return 'Latest · ${AppDateUtils.relativeDay(reading.at)}';
  }

  HealthTrend get trend => _reading?.trend ?? HealthTrend.flat;

  bool get hasChange => _reading?.previous != null;

  bool? get isImproving {
    if (trend == HealthTrend.flat) return null;
    final reading = _reading;
    final previous = reading?.previous;
    final range = kind.recommendedRange;
    if (reading != null && previous != null && range != null) {
      final now = _distanceTo(range, reading.value);
      final before = _distanceTo(range, previous);
      if (now == before) return null;
      return now < before;
    }
    final higherIsBetter = kind.higherIsBetter;
    if (higherIsBetter == null) return null;
    return (trend == HealthTrend.up) == higherIsBetter;
  }

  double _distanceTo(({double low, double high}) range, double value) {
    if (value < range.low) return range.low - value;
    if (value > range.high) return value - range.high;
    return 0;
  }

  IconData get changeIcon => switch (trend) {
    HealthTrend.up => AppIcons.trendUp,
    HealthTrend.down => AppIcons.trendDown,
    HealthTrend.flat => AppIcons.insight,
  };

  String get changeLabel {
    final reading = _reading;
    final previous = reading?.previous;
    if (reading == null || previous == null || trend == HealthTrend.flat) {
      return 'No change';
    }
    final delta = kind.formatWithUnit((reading.value - previous).abs());
    return trend == HealthTrend.up ? 'Up $delta' : 'Down $delta';
  }

  String get changeCaption => 'vs previous ${kind.dayNoun}';

  List<HealthMetricInsight> get insights => [
    ?_targetInsight,
    ?_averageInsight,
    ?_dayRangeInsight,
  ];

  HealthMetricInsight? get _targetInsight {
    final reading = _reading;
    final range = kind.recommendedRange;
    if (reading == null || range == null) return null;
    final value = reading.value;
    final target = kind.formatRange(range.low, range.high);
    final label = value < range.low
        ? '${kind.formatWithUnit(range.low - value)} below the recommended '
              '$target'
        : value > range.high
        ? '${kind.formatWithUnit(value - range.high)} above the recommended '
              '$target'
        : 'Within the recommended $target';
    return HealthMetricInsight(icon: AppIcons.target, label: label);
  }

  HealthMetricInsight? get _averageInsight {
    final reading = _reading;
    if (reading == null) return null;
    final from = AppDateUtils.addDays(DateTime.now(), 1 - _baselineDays);
    final latestDay = AppDateUtils.dateOnly(reading.at);
    final baseline = [
      for (final sample in reading.historySince(from))
        if (!AppDateUtils.isSameDay(sample.at, latestDay)) sample.value,
    ];
    if (baseline.length < _minBaselineCount) return null;
    final average = baseline.reduce((a, b) => a + b) / baseline.length;
    final difference = reading.value - average;
    final gap = difference.abs();
    final isInLine =
        gap <= average.abs() * _inLineShare ||
        kind.format(gap) == kind.format(0);
    final label = isInLine
        ? 'In line with your $_baselineDays-day average'
        : '${kind.formatWithUnit(gap)} ${difference > 0 ? 'above' : 'below'} '
              'your $_baselineDays-day average';
    return HealthMetricInsight(icon: AppIcons.insight, label: label);
  }

  HealthMetricInsight? get _dayRangeInsight {
    final reading = _reading;
    final low = reading?.low;
    final high = reading?.high;
    if (reading == null || !reading.hasRange || low == null || high == null) {
      return null;
    }
    return HealthMetricInsight(
      icon: kind.icon,
      label: 'Ranged ${kind.formatRange(low, high)} through the day',
    );
  }

  String? get recommendedValue {
    final range = kind.recommendedRange;
    if (range == null) return null;
    return kind.formatRange(range.low, range.high);
  }

  List<HealthSample> get _rangeSamples {
    final reading = _reading;
    if (reading == null) return const [];
    final from = AppDateUtils.addDays(DateTime.now(), 1 - _range.days);
    return reading.historySince(from);
  }

  List<double> get chartSamples => [
    for (final sample in _rangeSamples) sample.value,
  ];

  bool get hasChart => chartSamples.length >= 2;

  bool get showDots => chartSamples.length <= _maxDotCount;

  ({double min, double step, int gaps})? get _axis {
    final samples = chartSamples;
    if (samples.isEmpty) return null;
    final low = samples.reduce(math.min);
    final high = samples.reduce(math.max);
    final padding = math.max((high - low) * _axisPadding, kind.minAxisStep / 2);
    final floor = low >= 0 ? math.max(0.0, low - padding) : low - padding;
    final ceiling = high + padding;
    var step = _niceStep(
      math.max((ceiling - floor) / _maxAxisGaps, kind.minAxisStep),
    );
    while (true) {
      final min = _snapDown(floor, step);
      final gaps = math.max(
        _minAxisGaps,
        ((ceiling - min) / step - _epsilon).ceil(),
      );
      if (gaps <= _maxAxisGaps) return (min: min, step: step, gaps: gaps);
      step = _niceStep(step * _stepGrowth);
    }
  }

  double _snapDown(double value, double step) =>
      (value / step + _epsilon).floorToDouble() * step;

  double _niceStep(double raw) {
    if (kind == HealthMetricKind.sleep) {
      for (final step in _durationSteps) {
        if (step >= raw) return step;
      }
      return raw.ceilToDouble();
    }
    final magnitude = math
        .pow(10, (math.log(raw) / math.ln10).floor())
        .toDouble();
    for (final multiplier in _stepMultipliers) {
      final step = multiplier * magnitude;
      if (step >= raw - _epsilon) return step;
    }
    return raw;
  }

  double get axisMin => _axis?.min ?? 0;

  double get axisMax {
    final axis = _axis;
    if (axis == null) return 0;
    return axis.min + axis.step * axis.gaps;
  }

  List<String> get axisLabels {
    final axis = _axis;
    if (!hasChart || axis == null) return const [];
    return [
      for (var index = axis.gaps; index >= 0; index--)
        kind.formatCompact(axis.min + axis.step * index),
    ];
  }

  List<String> get dateLabels {
    final samples = _rangeSamples;
    if (samples.length < 2) return const [];
    final count = math.min(_dateLabelCount, samples.length);
    final step = (samples.length - 1) / (count - 1);
    return [
      for (var index = 0; index < count; index++)
        _axisDateOf(samples[(step * index).round()].at),
    ];
  }

  String _axisDateOf(DateTime date) => _range == HealthMetricRange.year
      ? AppDateUtils.shortMonthYear(date)
      : AppDateUtils.shortMonthDay(date);

  String _dayOf(DateTime date) => _range == HealthMetricRange.year
      ? AppDateUtils.dayMonth(date, withYear: true)
      : AppDateUtils.relativeDay(date);

  List<AppLineChartPointLabel> get pointLabels => [
    for (final sample in _rangeSamples)
      AppLineChartPointLabel(
        value: kind.formatWithUnit(sample.value),
        caption: _dayOf(sample.at),
      ),
  ];

  double? get _average {
    final samples = chartSamples;
    if (samples.isEmpty) return null;
    return samples.reduce((a, b) => a + b) / samples.length;
  }

  double? get referenceValue => hasChart ? _average : null;

  String get averageValue {
    final average = _average;
    return average == null ? _empty : kind.format(average);
  }

  String get averageCaption => kind.dayCountLabel(chartSamples.length);

  HealthSample? get _lowest {
    final samples = _rangeSamples;
    if (samples.isEmpty) return null;
    return samples.reduce((a, b) => b.value < a.value ? b : a);
  }

  HealthSample? get _highest {
    final samples = _rangeSamples;
    if (samples.isEmpty) return null;
    return samples.reduce((a, b) => b.value > a.value ? b : a);
  }

  String get lowestValue {
    final lowest = _lowest;
    return lowest == null ? _empty : kind.format(lowest.value);
  }

  String get lowestCaption {
    final lowest = _lowest;
    return lowest == null ? '' : _dayOf(lowest.at);
  }

  String get highestValue {
    final highest = _highest;
    return highest == null ? _empty : kind.format(highest.value);
  }

  String get highestCaption {
    final highest = _highest;
    return highest == null ? '' : _dayOf(highest.at);
  }

  List<HealthMetricHistoryRow> get _allHistoryRows {
    final samples = _rangeSamples.reversed.toList();
    final min = axisMin;
    final span = axisMax - min;
    return [
      for (var index = 0; index < samples.length; index++)
        HealthMetricHistoryRow(
          dateLabel: _dayOf(samples[index].at),
          valueLabel: kind.formatWithUnit(samples[index].value),
          progress: span <= 0
              ? 1
              : ((samples[index].value - min) / span).clamp(
                  _minBarProgress,
                  1.0,
                ),
          isLatest: index == 0,
        ),
    ];
  }

  List<HealthMetricHistoryRow> get historyRows {
    final rows = _allHistoryRows;
    if (_isHistoryExpanded || rows.length <= _collapsedHistoryCount) {
      return rows;
    }
    return rows.take(_collapsedHistoryCount).toList();
  }

  bool get hasHistory => _rangeSamples.isNotEmpty;

  bool get canToggleHistory => _rangeSamples.length > _collapsedHistoryCount;

  String get historyToggleLabel =>
      _isHistoryExpanded ? showLessLabel : 'Show all (${_rangeSamples.length})';
}
