import 'package:floww/core/habits/models/tracked_reminder.dart';

class HabitReminder {
  const HabitReminder({
    required this.habitId,
    required this.title,
    required this.body,
    required this.at,
    this.tracked,
  });

  factory HabitReminder.tracked(
    TrackedReminder tracked, {
    required String habitId,
    required DateTime at,
  }) {
    final copy = tracked.current;
    return HabitReminder(
      habitId: habitId,
      title: copy.title,
      body: copy.body,
      at: at,
      tracked: tracked,
    );
  }

  final String habitId;
  final String title;
  final String body;
  final DateTime at;
  final TrackedReminder? tracked;
}
