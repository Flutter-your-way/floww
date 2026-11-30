import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';

class CalisthenicsCopy {
  CalisthenicsCopy._();

  static const String bodyCheck = 'Body check';
  static const String levelTest = 'Level test';
  static const String levelUpTest = 'Level-up test';

  static final RegExp _skillStage = RegExp(r'\bSK-([A-Z0-9]+)-(\d+)\b');
  static final RegExp _skill = RegExp(r'\bSK-[A-Z0-9]+\b');
  static final RegExp _exercise = RegExp(r'\bEX-\d{4}\b');
  static final RegExp _program = RegExp(r'\b(?:UB|BG|BI|IA|AD)-0\d\b');
  static final RegExp _screen = RegExp(r'\bS(\d{1,2})\b');
  static final RegExp _handstand = RegExp(r'\bHS(\d)\b');
  static final RegExp _level = RegExp(r'\b(UB|BG|BI|IA|AD)\b');
  static final RegExp _screening = RegExp(r'\b[Ss]creening\b');
  static final RegExp _retest = RegExp(r'\b[Rr]e-?test(s|ed|ing)?\b');
  static final RegExp _entryGate = RegExp(r'\b[Ee]ntry gate(s)?\b');
  static final RegExp _gate = RegExp(r'\bgate(s)?\b');

  static String levelName(CalLevel level) =>
      level.title.replaceAll(' → ', ' to ');

  static String readable(String text) {
    if (text.isEmpty) return text;
    var result = text.replaceAllMapped(_skillStage, (match) {
      final skillId = 'SK-${match[1]}';
      final stage = CalisthenicsLibrary.stageOf(skillId, int.parse(match[2]!));
      return stage?.name ?? match[0]!;
    });
    result = result.replaceAllMapped(
      _skill,
      (match) => CalisthenicsLibrary.skill(match[0])?.name ?? match[0]!,
    );
    result = result.replaceAllMapped(
      _exercise,
      (match) => CalisthenicsLibrary.exercise(match[0]!)?.name ?? match[0]!,
    );
    result = result.replaceAllMapped(
      _program,
      (match) => CalisthenicsLibrary.program(match[0])?.name ?? match[0]!,
    );
    result = result.replaceAllMapped(_screen, (match) {
      final screen = CalisthenicsLibrary.screen(match[0]!);
      return screen == null ? match[0]! : screen.name.toLowerCase();
    });
    result = result.replaceAllMapped(
      _handstand,
      (match) => 'handstand stage ${match[1]}',
    );
    result = result.replaceAllMapped(_level, (match) {
      final level = CalLevel.fromCode(match[1]);
      return level == null ? match[0]! : levelName(level);
    });
    result = result.replaceAllMapped(
      _screening,
      (match) =>
          match[0]!.startsWith('S') ? bodyCheck : bodyCheck.toLowerCase(),
    );
    result = result.replaceAllMapped(
      _retest,
      (match) =>
          '${match[0]!.startsWith('R') ? levelUpTest : levelUpTest.toLowerCase()}'
          '${match[1] == 's' ? 's' : ''}',
    );
    result = result.replaceAllMapped(
      _entryGate,
      (match) =>
          '${match[0]!.startsWith('E') ? levelTest : levelTest.toLowerCase()}'
          '${match[1] ?? ''}',
    );
    return result.replaceAllMapped(_gate, (match) => 'test${match[1] ?? ''}');
  }
}
