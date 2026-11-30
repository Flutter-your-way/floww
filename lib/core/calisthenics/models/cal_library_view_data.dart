enum CalHubSection {
  program,
  retest,
  screening,
  skills,
  levels,
  ladders,
  routine,
  conditioning,
  adaptations,
  principles,
}

class CalRoutineItem {
  const CalRoutineItem({
    required this.moveId,
    required this.name,
    required this.detail,
  });

  final String moveId;
  final String name;
  final String detail;
}

class CalHubTileItem {
  const CalHubTileItem({
    required this.section,
    required this.title,
    required this.subtitle,
    this.what,
    this.when,
    this.actionLabel,
    this.isAlert = false,
  });

  final CalHubSection section;
  final String title;
  final String subtitle;
  final String? what;
  final String? when;
  final String? actionLabel;
  final bool isAlert;
}

class CalLibraryOverview {
  const CalLibraryOverview({
    required this.programTitle,
    required this.programSubtitle,
    required this.dayName,
    required this.warmUp,
    required this.coolDown,
    required this.tiles,
  });

  final String programTitle;
  final String programSubtitle;
  final String dayName;
  final List<CalRoutineItem> warmUp;
  final List<CalRoutineItem> coolDown;
  final List<CalHubTileItem> tiles;
}

class CalLadderStepItem {
  const CalLadderStepItem({
    required this.step,
    required this.name,
    required this.levelLabel,
    required this.target,
    required this.advanceWhen,
    required this.regressIf,
    required this.cues,
    required this.isYourLevel,
  });

  final int step;
  final String name;
  final String levelLabel;
  final String target;
  final String advanceWhen;
  final String regressIf;
  final String cues;
  final bool isYourLevel;
}

class CalLadderItem {
  const CalLadderItem({required this.name, required this.steps});

  final String name;
  final List<CalLadderStepItem> steps;
}

class CalSkillCardItem {
  const CalSkillCardItem({
    required this.id,
    required this.name,
    required this.tierLabel,
    required this.levels,
    required this.stageLabel,
    required this.statusLabel,
    required this.isLocked,
    required this.isReady,
    required this.isPrimary,
    required this.isSecondary,
    required this.canBeGoal,
  });

  final String id;
  final String name;
  final String tierLabel;
  final String levels;
  final String stageLabel;
  final String statusLabel;
  final bool isLocked;
  final bool isReady;
  final bool isPrimary;
  final bool isSecondary;
  final bool canBeGoal;
}

class CalStageItem {
  const CalStageItem({
    required this.exerciseId,
    required this.title,
    required this.levelLabel,
    required this.prescription,
    required this.advanceWhen,
    required this.cues,
    required this.errors,
    required this.isCurrent,
    required this.isLocked,
  });

  final String exerciseId;
  final String title;
  final String levelLabel;
  final String prescription;
  final String advanceWhen;
  final String cues;
  final String errors;
  final bool isCurrent;
  final bool isLocked;
}

class CalScreenItem {
  const CalScreenItem({
    required this.id,
    required this.title,
    required this.how,
    required this.pass,
    required this.onFail,
    required this.locks,
    required this.retest,
    required this.passed,
    required this.isDue,
  });

  final String id;
  final String title;
  final String how;
  final String pass;
  final String onFail;
  final String locks;
  final String retest;
  final bool? passed;
  final bool isDue;
}

class CalGateInputItem {
  const CalGateInputItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.max,
    required this.gate,
    required this.value,
  });

  final String id;
  final String name;
  final String unit;
  final double max;
  final double gate;
  final double value;

  bool get passes => value >= gate;
}

class CalProgramCardItem {
  const CalProgramCardItem({
    required this.id,
    required this.courseId,
    required this.title,
    required this.tagline,
    required this.meta,
    required this.entry,
    required this.exit,
    required this.isCurrent,
    required this.isAddOn,
  });

  final String id;
  final String courseId;
  final String title;
  final String tagline;
  final String meta;
  final String entry;
  final String exit;
  final bool isCurrent;
  final bool isAddOn;
}

class CalLevelGroupItem {
  const CalLevelGroupItem({
    required this.title,
    required this.intro,
    required this.gatesLine,
    required this.programs,
    required this.isYourLevel,
  });

  final String title;
  final String intro;
  final String gatesLine;
  final List<CalProgramCardItem> programs;
  final bool isYourLevel;
}

class CalInfoRowItem {
  const CalInfoRowItem({required this.title, required this.lines});

  final String title;
  final List<String> lines;
}
