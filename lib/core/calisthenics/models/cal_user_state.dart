class CalScreenResult {
  const CalScreenResult({required this.passed, required this.date});

  final bool passed;
  final DateTime date;

  Map<String, dynamic> toMap() => {
    'passed': passed,
    'date': date.toIso8601String(),
  };

  static CalScreenResult? fromMap(Object? value) {
    if (value is! Map) return null;
    final passed = value['passed'];
    final date = DateTime.tryParse('${value['date']}');
    if (passed is! bool || date == null) return null;
    return CalScreenResult(passed: passed, date: date);
  }
}

class CalStageRecord {
  const CalStageRecord({required this.stage, required this.updatedAt});

  final int stage;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
    'stage': stage,
    'updatedAt': updatedAt.toIso8601String(),
  };

  static CalStageRecord? fromMap(Object? value) {
    if (value is! Map) return null;
    final stage = value['stage'];
    final date = DateTime.tryParse('${value['updatedAt']}');
    if (stage is! num || date == null) return null;
    return CalStageRecord(stage: stage.toInt(), updatedAt: date);
  }
}

class CalUserState {
  const CalUserState({
    this.programId,
    this.addOnId,
    this.queuedProgramId,
    this.startWeek = 1,
    this.startedOn,
    this.screens = const {},
    this.stages = const {},
    this.primarySkill,
    this.secondarySkill,
    this.hasSkillGoals = false,
    this.retest = const {},
    this.retestOn,
    this.pathwayNote,
    this.blockStart,
  });

  static const CalUserState empty = CalUserState();

  final String? programId;
  final String? addOnId;
  final String? queuedProgramId;
  final int startWeek;
  final DateTime? startedOn;
  final Map<String, CalScreenResult> screens;
  final Map<String, CalStageRecord> stages;
  final String? primarySkill;
  final String? secondarySkill;
  final bool hasSkillGoals;
  final Map<String, double> retest;
  final DateTime? retestOn;
  final String? pathwayNote;
  final DateTime? blockStart;

  int? weekAt(DateTime date, int totalWeeks) {
    final start = startedOn;
    if (start == null) return null;
    final from = DateTime(start.year, start.month, start.day);
    final day = DateTime(date.year, date.month, date.day);
    final elapsed = day.difference(from).inDays;
    if (elapsed < 0) return startWeek;
    final week = startWeek + elapsed ~/ DateTime.daysPerWeek;
    return week.clamp(1, totalWeeks);
  }

  CalUserState copyWith({
    String? programId,
    String? addOnId,
    bool clearAddOn = false,
    String? queuedProgramId,
    bool clearQueued = false,
    int? startWeek,
    DateTime? startedOn,
    Map<String, CalScreenResult>? screens,
    Map<String, CalStageRecord>? stages,
    String? primarySkill,
    String? secondarySkill,
    bool clearSecondary = false,
    bool? hasSkillGoals,
    Map<String, double>? retest,
    DateTime? retestOn,
    String? pathwayNote,
    DateTime? blockStart,
  }) => CalUserState(
    programId: programId ?? this.programId,
    addOnId: clearAddOn ? null : addOnId ?? this.addOnId,
    queuedProgramId: clearQueued
        ? null
        : queuedProgramId ?? this.queuedProgramId,
    startWeek: startWeek ?? this.startWeek,
    startedOn: startedOn ?? this.startedOn,
    screens: screens ?? this.screens,
    stages: stages ?? this.stages,
    primarySkill: primarySkill ?? this.primarySkill,
    secondarySkill: clearSecondary
        ? null
        : secondarySkill ?? this.secondarySkill,
    hasSkillGoals: hasSkillGoals ?? this.hasSkillGoals,
    retest: retest ?? this.retest,
    retestOn: retestOn ?? this.retestOn,
    pathwayNote: pathwayNote ?? this.pathwayNote,
    blockStart: blockStart ?? this.blockStart,
  );

  Map<String, dynamic> toMap() => {
    'programId': programId,
    'addOnId': addOnId,
    'queuedProgramId': queuedProgramId,
    'startWeek': startWeek,
    'startedOn': startedOn?.toIso8601String(),
    'screens': {
      for (final entry in screens.entries) entry.key: entry.value.toMap(),
    },
    'stages': {
      for (final entry in stages.entries) entry.key: entry.value.toMap(),
    },
    'primarySkill': primarySkill,
    'secondarySkill': secondarySkill,
    'hasSkillGoals': hasSkillGoals,
    'retest': retest,
    'retestOn': retestOn?.toIso8601String(),
    'pathwayNote': pathwayNote,
    'blockStart': blockStart?.toIso8601String(),
  };

  static CalUserState fromMap(Map<String, dynamic>? map) {
    if (map == null) return empty;
    String? text(String key) => map[key] is String ? map[key] as String : null;
    DateTime? date(String key) => DateTime.tryParse('${map[key]}');
    final screens = <String, CalScreenResult>{};
    if (map['screens'] case final Map raw) {
      for (final entry in raw.entries) {
        final result = CalScreenResult.fromMap(entry.value);
        if (result != null) screens['${entry.key}'] = result;
      }
    }
    final stages = <String, CalStageRecord>{};
    if (map['stages'] case final Map raw) {
      for (final entry in raw.entries) {
        final record = CalStageRecord.fromMap(entry.value);
        if (record != null) stages['${entry.key}'] = record;
      }
    }
    final retest = <String, double>{};
    if (map['retest'] case final Map raw) {
      for (final entry in raw.entries) {
        if (entry.value case final num value) {
          retest['${entry.key}'] = value.toDouble();
        }
      }
    }
    final startWeek = map['startWeek'];
    return CalUserState(
      programId: text('programId'),
      addOnId: text('addOnId'),
      queuedProgramId: text('queuedProgramId'),
      startWeek: startWeek is num ? startWeek.toInt() : 1,
      startedOn: date('startedOn'),
      screens: screens,
      stages: stages,
      primarySkill: text('primarySkill'),
      secondarySkill: text('secondarySkill'),
      hasSkillGoals: map['hasSkillGoals'] == true,
      retest: retest,
      retestOn: date('retestOn'),
      pathwayNote: text('pathwayNote'),
      blockStart: date('blockStart'),
    );
  }
}
