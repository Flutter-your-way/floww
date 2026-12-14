import 'package:floww/config/utils/dates/app_date_utils.dart';
import 'package:floww/core/workout/models/key_slot.dart';

class KeySessionPlanner {
  const KeySessionPlanner._();

  static const int maxCarryPerWeek = 1;
  static const int weeklyKeyMinimum = 2;
  static const int spacingDays = 2;
  static const int guardWeekday = DateTime.thursday;

  static int _gap(DateTime a, DateTime b) => AppDateUtils.dateOnly(
    a,
  ).difference(AppDateUtils.dateOnly(b)).inDays.abs();

  static bool passes(
    KeySlot moved,
    DateTime day,
    Iterable<KeySlot> neighbours,
  ) {
    for (final other in neighbours) {
      final gap = _gap(other.date, day);
      if (gap == 0) continue;
      if (gap < spacingDays &&
          other.marks.intersection(moved.marks).isNotEmpty) {
        return false;
      }
      if (gap == 1 && other.heavy.intersection(moved.heavy).isNotEmpty) {
        return false;
      }
    }
    return true;
  }

  static KeyMove? moveOf({
    required KeySlot missed,
    required List<KeySlot> upcoming,
    required List<KeySlot> done,
    required int carriedThisWeek,
  }) {
    if (!missed.isKey || carriedThisWeek >= maxCarryPerWeek) return null;
    final weekEnd = AppDateUtils.endOfWeek(missed.date);
    final planned = {
      for (final slot in upcoming) AppDateUtils.dateKey(slot.date): slot,
    };
    for (
      var day = AppDateUtils.addDays(AppDateUtils.dateOnly(missed.date), 1);
      !day.isAfter(weekEnd);
      day = AppDateUtils.addDays(day, 1)
    ) {
      final current = planned[AppDateUtils.dateKey(day)];
      if (current != null && current.isKey) continue;
      final neighbours = [
        ...done,
        for (final slot in upcoming)
          if (!AppDateUtils.isSameDay(slot.date, day)) slot,
      ];
      if (!passes(missed, day, neighbours)) continue;
      return KeyMove(to: day, replaces: current != null);
    }
    return null;
  }

  static bool fridayBecomesKey({
    required DateTime today,
    required int keyDone,
    int minimum = weeklyKeyMinimum,
  }) => today.weekday == guardWeekday && keyDone < minimum;

  static String moveNoteOf(KeyMove move) =>
      ' WAVE moved it to ${AppDateUtils.weekdayName(move.to)}'
      '${move.replaces ? ', in place of that day\'s lighter session' : ''}.';
}
