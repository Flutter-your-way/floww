class CalTextPair {
  const CalTextPair(this.title, this.text);

  final String title;
  final String text;
}

class CalLadderStep {
  const CalLadderStep({
    required this.ladderId,
    required this.track,
    required this.step,
    required this.exercise,
    required this.target,
    required this.advanceWhen,
    required this.regressIf,
    required this.cues,
    required this.levels,
    required this.source,
  });

  final String ladderId;
  final String track;
  final int step;
  final String exercise;
  final String target;
  final String advanceWhen;
  final String regressIf;
  final String cues;
  final String levels;
  final String source;
}

class CalPathwayStep {
  const CalPathwayStep({
    required this.step,
    required this.condition,
    required this.run,
    required this.runWith,
    required this.layout,
    required this.next,
  });

  final String step;
  final String condition;
  final String run;
  final String runWith;
  final String layout;
  final String next;
}

class CalLevelMove {
  const CalLevelMove({
    required this.from,
    required this.to,
    required this.gates,
    required this.weeks,
    required this.ifMissed,
    required this.skillNote,
  });

  final String from;
  final String to;
  final String gates;
  final String weeks;
  final String ifMissed;
  final String skillNote;
}

class CalAdaptation {
  const CalAdaptation({
    required this.situation,
    required this.risk,
    required this.adaptation,
    required this.altGate,
    required this.affects,
  });

  final String situation;
  final String risk;
  final String adaptation;
  final String altGate;
  final String affects;
}

class CalAerobicTarget {
  const CalAerobicTarget({
    required this.level,
    required this.zoneTwo,
    required this.intervals,
    required this.notes,
  });

  final String level;
  final String zoneTwo;
  final String intervals;
  final String notes;
}

class CalMobilityTarget {
  const CalMobilityTarget({
    required this.need,
    required this.target,
    required this.test,
    required this.drills,
  });

  final String need;
  final String target;
  final String test;
  final String drills;
}

class CalPrinciple {
  const CalPrinciple({
    required this.principle,
    required this.application,
    required this.basis,
  });

  final String principle;
  final String application;
  final String basis;
}

class CalEngineRule {
  const CalEngineRule({
    required this.number,
    required this.condition,
    required this.action,
    required this.why,
  });

  final int number;
  final String condition;
  final String action;
  final String why;
}

class CalLevelCatalogue {
  const CalLevelCatalogue({
    required this.level,
    required this.title,
    required this.intro,
    required this.gatesLine,
    required this.programIds,
    required this.exerciseIds,
  });

  final String level;
  final String title;
  final String intro;
  final String gatesLine;
  final List<String> programIds;
  final List<String> exerciseIds;
}
