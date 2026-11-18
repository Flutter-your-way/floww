import 'package:floww/core/calisthenics/models/cal_plan.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';

class CalEntryKey {
  const CalEntryKey({
    required this.programCode,
    required this.day,
    required this.week,
    required this.kind,
    required this.seq,
  });

  static final RegExp _pattern = RegExp(
    r'^cal-([a-z]{2}\d{2})-(\d+)-(\d+)-([wmc])(\d+)-',
  );

  final String programCode;
  final int day;
  final int week;
  final CalItemKind kind;
  final int seq;

  String get prefix => 'cal-$programCode-$day-$week-${kind.code}$seq-';

  String idFor(String exerciseId) => '$prefix$exerciseId';

  WorkoutSectionKind get section => switch (kind) {
    CalItemKind.warmUp => WorkoutSectionKind.warmUp,
    CalItemKind.main => WorkoutSectionKind.main,
    CalItemKind.coolDown => WorkoutSectionKind.coolDown,
  };

  static CalEntryKey of(CalPlannedItem item) => CalEntryKey(
    programCode: item.programId.replaceAll('-', '').toLowerCase(),
    day: item.day,
    week: item.week,
    kind: item.kind,
    seq: item.seq,
  );

  static CalEntryKey? parse(String entryId) {
    final match = _pattern.firstMatch(entryId);
    if (match == null) return null;
    final kind = CalItemKind.fromCode(match.group(4)!);
    if (kind == null) return null;
    return CalEntryKey(
      programCode: match.group(1)!,
      day: int.parse(match.group(2)!),
      week: int.parse(match.group(3)!),
      kind: kind,
      seq: int.parse(match.group(5)!),
    );
  }
}
