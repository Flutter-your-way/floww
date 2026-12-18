import 'dart:math' as math;

class BalancedRows {
  const BalancedRows._();

  static const double _tolerance = 0.5;

  static List<List<double>> layout(
    List<double> natural,
    double maxWidth,
    double gap,
  ) {
    if (natural.isEmpty) return const [];
    if (!maxWidth.isFinite) return [natural];
    final rows = _greedyRowCount(natural, maxWidth, gap);
    for (final counts in _splitsOf(natural.length, rows)) {
      final cells = _fit(natural, counts, maxWidth, gap);
      if (cells != null) return cells;
    }
    return [
      for (final width in natural) [math.min(width, maxWidth)],
    ];
  }

  static int _greedyRowCount(
    List<double> natural,
    double maxWidth,
    double gap,
  ) {
    var rows = 1;
    var used = 0.0;
    var count = 0;
    for (final width in natural) {
      final next = count == 0 ? width : used + gap + width;
      if (count > 0 && next > maxWidth + _tolerance) {
        rows++;
        used = width;
        count = 1;
      } else {
        used = next;
        count++;
      }
    }
    return rows;
  }

  static List<List<int>> _splitsOf(int total, int rows) {
    final splits = <List<int>>[];
    void build(List<int> prefix, int left, int slots) {
      if (slots == 1) {
        splits.add([...prefix, left]);
        return;
      }
      for (var take = left - slots + 1; take >= 1; take--) {
        build([...prefix, take], left - take, slots - 1);
      }
    }

    build(const [], total, rows);
    int spread(List<int> counts) =>
        counts.reduce(math.max) - counts.reduce(math.min);
    int frontHeavy(List<int> a, List<int> b) {
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return b[i].compareTo(a[i]);
      }
      return 0;
    }

    splits.sort((a, b) {
      final bySpread = spread(a).compareTo(spread(b));
      return bySpread != 0 ? bySpread : frontHeavy(a, b);
    });
    return splits;
  }

  static List<List<double>>? _fit(
    List<double> natural,
    List<int> counts,
    double maxWidth,
    double gap,
  ) {
    final rows = <List<double>>[];
    var start = 0;
    for (final count in counts) {
      final row = natural.sublist(start, start + count);
      start += count;
      final room = maxWidth - gap * (count - 1);
      final needed = row.fold<double>(0, (sum, width) => sum + width);
      if (needed > room + _tolerance) return null;
      rows.add(_fill(row, room));
    }
    return rows;
  }

  static List<double> _fill(List<double> natural, double room) {
    final cells = List<double?>.filled(natural.length, null);
    var remaining = room;
    var open = natural.length;
    var changed = true;
    while (changed && open > 0) {
      changed = false;
      final share = remaining / open;
      for (var i = 0; i < natural.length; i++) {
        if (cells[i] == null && natural[i] > share) {
          cells[i] = natural[i];
          remaining -= natural[i];
          open--;
          changed = true;
        }
      }
    }
    final share = open > 0 ? remaining / open : 0.0;
    return [for (final cell in cells) cell ?? share];
  }
}
