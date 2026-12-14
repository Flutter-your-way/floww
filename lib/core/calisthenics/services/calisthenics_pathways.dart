import 'package:floww/core/calisthenics/data/generated/cal_reference_data.dart';
import 'package:floww/core/calisthenics/models/cal_level.dart';
import 'package:floww/core/calisthenics/models/cal_reference.dart';
import 'package:floww/core/calisthenics/services/calisthenics_copy.dart';
import 'package:floww/core/calisthenics/services/calisthenics_library.dart';
import 'package:floww/core/calisthenics/services/calisthenics_placement.dart';

class CalPathwayDecision {
  const CalPathwayDecision({
    required this.step,
    required this.programId,
    required this.title,
    required this.message,
    this.addOnId,
    this.queuedProgramId,
    this.startWeek = 1,
    this.movesUp = false,
    this.rotatesSkills = false,
  });

  final String step;
  final String programId;
  final String? addOnId;
  final String? queuedProgramId;
  final int startWeek;
  final String title;
  final String message;
  final bool movesUp;
  final bool rotatesSkills;

  bool get isRepeat => startWeek > 1;
}

class CalisthenicsPathways {
  CalisthenicsPathways._();

  static const String addOn = 'UB-04';
  static const String push = 'UB-02';
  static const String pull = 'UB-03';
  static const String foundation = 'UB-01';
  static const int foundationRepeatWeek = 3;
  static const int repeatWeeks = 4;

  static const List<String> _ladder = ['BG-01', 'BI-01', 'IA-01', 'AD-01'];

  static String _nameOf(String id) => CalisthenicsCopy.programNameOf(id) ?? id;

  static String _withAddOn(String id) => '${_nameOf(id)} + ${_nameOf(addOn)}';

  static CalPathwayStep? stepOf(String code) {
    for (final step in CalReferenceData.pathway) {
      if (step.step == code) return step;
    }
    return null;
  }

  static CalLevelMove? moveFrom(String programId) {
    for (final move in CalReferenceData.levelMoves) {
      if (move.from == programId) return move;
    }
    return null;
  }

  static bool isUltraBeginner(String programId) =>
      CalisthenicsLibrary.program(programId)?.level == CalLevel.ub;

  static String? addOnFor(String programId) =>
      programId == push || programId == pull ? addOn : null;

  static CalPathwayDecision placementOf(
    Map<String, double> results, {
    bool useAlt = false,
  }) {
    final level = CalisthenicsPlacement.levelFor(results, useAlt: useAlt);
    final program = CalisthenicsPlacement.programFor(level);
    return CalPathwayDecision(
      step: level.code,
      programId: program.id,
      addOnId: addOnFor(program.id),
      title: 'Placed at ${level.title}',
      message:
          'Your day-1 tests placed you at ${level.title}. '
          '${program.name} starts now. If the first two sessions feel much '
          'harder than planned, WAVE drops you one level.',
    );
  }

  static CalPathwayDecision afterRetest(
    String programId,
    Map<String, double> results, {
    bool useAlt = false,
    String? queuedProgramId,
  }) {
    if (isUltraBeginner(programId)) {
      return _ultraBeginner(programId, results, useAlt, queuedProgramId);
    }
    final index = _ladder.indexOf(programId);
    final program = CalisthenicsLibrary.program(programId);
    if (index < 0 || program == null) {
      return _start(foundation, '1', 'Start Ultra Beginner');
    }
    if (index == _ladder.length - 1) {
      final move = moveFrom(programId);
      return CalPathwayDecision(
        step: 'AD',
        programId: programId,
        title: 'New Advanced block',
        message: '${move?.ifMissed ?? ''} ${move?.skillNote ?? ''}'.trim(),
        rotatesSkills: true,
      );
    }
    final next = CalisthenicsLibrary.program(_ladder[index + 1])!;
    final move = moveFrom(programId);
    if (CalisthenicsPlacement.clears(next.level, results, useAlt: useAlt)) {
      return CalPathwayDecision(
        step: '${program.level.code}→${next.level.code}',
        programId: next.id,
        title: 'Move up to ${_nameOf(next.id)}',
        message:
            'You passed the level test for '
                    '${CalisthenicsLibrary.targetNameOf(program.level) ?? next.level.standing}. '
                    '${move?.skillNote ?? ''}'
                .trim(),
        movesUp: true,
      );
    }
    final startWeek = program.weeks - repeatWeeks + 1;
    return CalPathwayDecision(
      step: '${program.level.code} repeat',
      programId: programId,
      title: 'Repeat weeks $startWeek–${program.weeks}',
      message:
          'Run the last $repeatWeeks weeks (Intensify/Peak) again at the same '
          'loads, then retest your gates.',
      startWeek: startWeek,
    );
  }

  static CalPathwayDecision _start(
    String programId,
    String step,
    String title,
  ) => CalPathwayDecision(
    step: step,
    programId: programId,
    addOnId: addOnFor(programId),
    title: title,
    message: stepOf(step)?.next ?? '',
  );

  static CalPathwayDecision _ultraBeginner(
    String programId,
    Map<String, double> results,
    bool useAlt,
    String? queuedProgramId,
  ) {
    bool passes(String id) {
      final gate = CalisthenicsPlacement.gateById(id);
      return gate != null &&
          CalisthenicsPlacement.passes(
            gate,
            CalLevel.bg,
            results,
            useAlt: useAlt,
          );
    }

    final pushOk = passes(CalisthenicsPlacement.pushUps);
    final pullOk = passes(CalisthenicsPlacement.pullUps);
    final squatOk = passes(CalisthenicsPlacement.squats);
    final plankOk = passes(CalisthenicsPlacement.plank);

    if (programId == push && queuedProgramId == pull) {
      final step = stepOf('2d');
      return CalPathwayDecision(
        step: '2d',
        programId: pull,
        addOnId: addOn,
        title: 'Next: ${_withAddOn(pull)}',
        message: step?.next ?? '',
      );
    }
    if (pushOk && pullOk && squatOk && plankOk) {
      final step = programId == foundation ? '2a' : '3';
      return CalPathwayDecision(
        step: step,
        programId: 'BG-01',
        title: 'Move up to ${_nameOf('BG-01')}',
        message: 'All four Beginner gates passed.',
        movesUp: true,
      );
    }
    if (!pushOk && !pullOk) {
      final step = stepOf('2d');
      return CalPathwayDecision(
        step: '2d',
        programId: push,
        addOnId: addOn,
        queuedProgramId: pull,
        title: '${_withAddOn(push)}, then ${_nameOf(pull)}',
        message: step?.layout ?? '',
      );
    }
    if (!pushOk) {
      final step = stepOf('2b');
      return CalPathwayDecision(
        step: '2b',
        programId: push,
        addOnId: addOn,
        title: _withAddOn(push),
        message: step?.layout ?? '',
      );
    }
    if (!pullOk) {
      final step = stepOf('2c');
      return CalPathwayDecision(
        step: '2c',
        programId: pull,
        addOnId: addOn,
        title: _withAddOn(pull),
        message: step?.layout ?? '',
      );
    }
    final step = stepOf('2e');
    return CalPathwayDecision(
      step: '2e',
      programId: foundation,
      title: 'Repeat ${_nameOf(foundation)} weeks $foundationRepeatWeek–8',
      message: step?.layout ?? '',
      startWeek: foundationRepeatWeek,
    );
  }
}
