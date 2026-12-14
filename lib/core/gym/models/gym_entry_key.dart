import 'package:floww/core/gym/models/gym_plan.dart';
import 'package:floww/core/workout/models/workout_section_kind.dart';

class GymEntryKey {
  const GymEntryKey({
    required this.programCode,
    required this.day,
    required this.week,
    required this.kind,
    required this.seq,
  });

  static final RegExp _pattern = RegExp(
    r'^gym-([a-z]{3}\d{2})-(\d+)-(\d+)-([wmc])(\d+)-',
  );

  final String programCode;
  final int day;
  final int week;
  final GymItemKind kind;
  final int seq;

  String get prefix => 'gym-$programCode-$day-$week-${kind.code}$seq-';

  String get slotPrefix => 'gym-$programCode-$day-';

  String idFor(String exerciseId) => '$prefix$exerciseId';

  WorkoutSectionKind get section => switch (kind) {
    GymItemKind.warmUp => WorkoutSectionKind.warmUp,
    GymItemKind.main => WorkoutSectionKind.main,
    GymItemKind.coolDown => WorkoutSectionKind.coolDown,
  };

  static GymEntryKey of(GymPlannedItem item) => GymEntryKey(
    programCode: item.programId.replaceAll('-', '').toLowerCase(),
    day: item.day,
    week: item.week,
    kind: item.kind,
    seq: item.seq,
  );

  static GymEntryKey? parse(String entryId) {
    final match = _pattern.firstMatch(entryId);
    if (match == null) return null;
    final kind = GymItemKind.fromCode(match.group(4)!);
    if (kind == null) return null;
    return GymEntryKey(
      programCode: match.group(1)!,
      day: int.parse(match.group(2)!),
      week: int.parse(match.group(3)!),
      kind: kind,
      seq: int.parse(match.group(5)!),
    );
  }
}
