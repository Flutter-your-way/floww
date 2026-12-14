import 'package:floww/core/progress/models/flow_score_report.dart';

class FlowScorePeriodCopy {
  const FlowScorePeriodCopy._();

  static const List<FlowScorePeriod> periods = FlowScorePeriod.values;

  static String chipLabel(FlowScorePeriod period) => switch (period) {
    FlowScorePeriod.week => 'Week',
    FlowScorePeriod.month => 'Month',
    FlowScorePeriod.year => 'Year',
  };

  static String unit(FlowScorePeriod period) => switch (period) {
    FlowScorePeriod.week => 'week',
    FlowScorePeriod.month => 'month',
    FlowScorePeriod.year => 'year',
  };

  static String bestLabel(FlowScorePeriod period) =>
      period == FlowScorePeriod.year ? 'Best Month' : 'Best Day';

  static String worstLabel(FlowScorePeriod period) =>
      period == FlowScorePeriod.year ? 'Worst Month' : 'Worst Day';

  static String averageLabel() => 'Average';

  static String relativeLabel(FlowScorePeriod period, int offset) =>
      switch (offset) {
        0 => 'This ${unit(period)}',
        -1 => 'Last ${unit(period)}',
        _ => '${-offset} ${unit(period)}s ago',
      };

  static String capitalized(String text) =>
      text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

  static String signed(int value) => '${value >= 0 ? '+' : ''}$value';
}
